import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(const MaterialApp(
    home: CleanupStatusPage(),
    debugShowCheckedModeBanner: false,
  ));
}

class CleanupStatusPage extends StatefulWidget {
  const CleanupStatusPage({super.key});

  @override
  State<CleanupStatusPage> createState() => _CleanupStatusPageState();
}

class _CleanupStatusPageState extends State<CleanupStatusPage> {
  String status = 'Initializing Firebase...';
  bool isCompleted = false;
  List<String> logs = [];

  void addLog(String message) {
    setState(() {
      logs.insert(0, message);
    });
  }

  @override
  void initState() {
    super.initState();
    startCleanup();
  }

  Future<void> startCleanup() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      
      final db = FirebaseFirestore.instance;

      // --- PHASE 1: DEDUPLICATE STATES ---
      setState(() => status = 'Deduplicating States...');
      addLog('Fetching states...');
      final stateDocs = await db.collection('states').get();
      Map<String, List<String>> statesByName = {};
      
      for (var doc in stateDocs.docs) {
        String name = doc.data()['name'] ?? 'Unknown';
        statesByName.putIfAbsent(name, () => []).add(doc.id);
      }

      for (var entry in statesByName.entries) {
        if (entry.value.length > 1) {
          String keptId = entry.value.first;
          List<String> dupeIds = entry.value.sublist(1);
          addLog('Merging State "${entry.key}": Keeping $keptId, removing ${dupeIds.length} copies');

          for (var dupeId in dupeIds) {
            // Update all cities pointing to this dupe
            final citiesToUpdate = await db.collection('cities').where('stateId', isEqualTo: dupeId).get();
            if (citiesToUpdate.docs.isNotEmpty) {
              WriteBatch updateBatch = db.batch();
              for (var cityDoc in citiesToUpdate.docs) {
                updateBatch.update(cityDoc.reference, {'stateId': keptId});
              }
              await updateBatch.commit();
              addLog('  Updated ${citiesToUpdate.docs.length} cities');
            }
            await db.collection('states').doc(dupeId).delete();
          }
        }
      }

      // --- PHASE 2: DEDUPLICATE CITIES ---
      setState(() => status = 'Deduplicating Cities...');
      addLog('Fetching cities...');
      final cityDocs = await db.collection('cities').get();
      Map<String, List<String>> citiesByKey = {}; // Key: "StateId|CityName"
      
      for (var doc in cityDocs.docs) {
        String stateId = doc.data()['stateId'] ?? '';
        String name = doc.data()['name'] ?? 'Unknown';
        String key = '$stateId|$name';
        citiesByKey.putIfAbsent(key, () => []).add(doc.id);
      }

      for (var entry in citiesByKey.entries) {
        if (entry.value.length > 1) {
          String keptId = entry.value.first;
          List<String> dupeIds = entry.value.sublist(1);
          String cityName = entry.key.split('|').last;
          addLog('Merging City "$cityName": Keeping $keptId, removing ${dupeIds.length} copies');

          for (var dupeId in dupeIds) {
            // Update all stops pointing to this dupe city
            final stopsToUpdate = await db.collection('stops').where('cityId', isEqualTo: dupeId).get();
            if (stopsToUpdate.docs.isNotEmpty) {
              WriteBatch updateBatch = db.batch();
              for (var stopDoc in stopsToUpdate.docs) {
                updateBatch.update(stopDoc.reference, {'cityId': keptId});
              }
              await updateBatch.commit();
              addLog('  Updated ${stopsToUpdate.docs.length} stops');
            }
            await db.collection('cities').doc(dupeId).delete();
          }
        }
      }

      // --- PHASE 3: DEDUPLICATE STOPS ---
      setState(() => status = 'Deduplicating Stops...');
      addLog('Fetching stops...');
      final stopDocs = await db.collection('stops').get();
      Map<String, List<String>> stopsByKey = {}; // Key: "CityId|StopName"
      
      for (var doc in stopDocs.docs) {
        String cityId = doc.data()['cityId'] ?? '';
        String name = doc.data()['name'] ?? 'Unknown';
        String key = '$cityId|$name';
        stopsByKey.putIfAbsent(key, () => []).add(doc.id);
      }

      for (var entry in stopsByKey.entries) {
        if (entry.value.length > 1) {
          String keptId = entry.value.first;
          List<String> dupeIds = entry.value.sublist(1);
          String stopName = entry.key.split('|').last;
          addLog('Merging Stop "$stopName": Keeping $keptId, removing ${dupeIds.length} copies');

          for (var dupeId in dupeIds) {
            // Updated for Multi-Stop Model: Update stopIds array and stopDetails map array in routes
            final routesSnap = await db.collection('routes').get();
            WriteBatch routeBatch = db.batch();
            int updatedCount = 0;

            for (var routeDoc in routesSnap.docs) {
              var data = routeDoc.data();
              List<dynamic> stopIds = List.from(data['stopIds'] ?? []);
              List<dynamic> stopDetails = List.from(data['stopDetails'] ?? []);
              bool changed = false;

              // Update stopIds
              for (int i = 0; i < stopIds.length; i++) {
                if (stopIds[i] == dupeId) {
                  stopIds[i] = keptId;
                  changed = true;
                }
              }

              // Update stopDetails
              for (var detail in stopDetails) {
                if (detail['stopId'] == dupeId) {
                  detail['stopId'] = keptId;
                  changed = true;
                }
              }

              if (changed) {
                routeBatch.update(routeDoc.reference, {
                  'stopIds': stopIds,
                  'stopDetails': stopDetails,
                });
                updatedCount++;
              }
            }

            if (updatedCount > 0) {
              await routeBatch.commit();
              addLog('  Updated $updatedCount routes containing this stop.');
            }
            
            await db.collection('stops').doc(dupeId).delete();
          }
        }
      }

      // --- PHASE 4: DEDUPLICATE ROUTES ---
      setState(() => status = 'Deduplicating Routes...');
      addLog('Fetching routes...');
      final routeDocs = await db.collection('routes').get();
      Map<String, List<String>> routesByKey = {}; // Key: "busName|busType|stopId1,stopId2,..."

      for (var doc in routeDocs.docs) {
        var data = doc.data();
        String busName = data['busName'] ?? '';
        String busType = data['busType'] ?? '';
        List<dynamic> stopIds = data['stopIds'] ?? [];
        String key = '$busName|$busType|${stopIds.join(',')}';
        routesByKey.putIfAbsent(key, () => []).add(doc.id);
      }

      for (var entry in routesByKey.entries) {
        if (entry.value.length > 1) {
          String keptId = entry.value.first;
          List<String> dupeIds = entry.value.sublist(1);
          String routeName = entry.key.split('|').first;
          addLog('Merging Route "$routeName": Keeping $keptId, removing ${dupeIds.length} duplicates');

          for (var dupeId in dupeIds) {
            await db.collection('routes').doc(dupeId).delete();
          }
        }
      }

      setState(() {
        status = 'Database cleanup completed successfully!';
        isCompleted = true;
      });
      addLog('Cleanup finished.');
    } catch (e) {
      setState(() => status = 'Error: $e');
      addLog('Error occurred: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(title: const Text('Database Cleanup'), backgroundColor: Colors.transparent, elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            if (!isCompleted && !status.startsWith('Error')) const LinearProgressIndicator(color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(status, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            const Text('Logs:', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(8)),
                child: ListView.builder(
                  itemCount: logs.length,
                  itemBuilder: (context, index) => Text(logs[index], style: const TextStyle(color: Colors.greenAccent, fontFamily: 'monospace', fontSize: 12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
