import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:csv/csv.dart';
import '../firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(const MaterialApp(
    home: BulkUploadStatusPage(),
    debugShowCheckedModeBanner: false,
  ));
}

class BulkUploadStatusPage extends StatefulWidget {
  const BulkUploadStatusPage({super.key});

  @override
  State<BulkUploadStatusPage> createState() => _BulkUploadStatusPageState();
}

class _BulkUploadStatusPageState extends State<BulkUploadStatusPage> {
  String status = 'Initializing Firebase...';
  double progress = 0;
  bool isCompleted = false;

  @override
  void initState() {
    super.initState();
    startBulkUpload();
  }

  Future<void> startBulkUpload() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      
      final db = FirebaseFirestore.instance;

      setState(() => status = 'Reading CSV file...');
      final csvData = await rootBundle.loadString('sample_locations.csv');
      List<List<dynamic>> rows = const CsvToListConverter().convert(csvData);

      if (rows.isEmpty || rows.length <= 1) {
        throw 'CSV file is empty or missing headers.';
      }

      // Remove header row
      rows.removeAt(0);

      setState(() => status = 'Processing ${rows.length} records...');

      // Maps to cache IDs and avoid duplicates
      Map<String, String> stateIds = {};
      Map<String, String> cityIds = {};

      int totalRows = rows.length;
      int processedRows = 0;

      WriteBatch batch = db.batch();
      int batchCount = 0;

      for (var row in rows) {
        if (row.length < 3) continue;

        String stateName = row[0].toString().trim();
        String cityName = row[1].toString().trim();
        String stopName = row[2].toString().trim();

        if (stateName.isEmpty || cityName.isEmpty || stopName.isEmpty) continue;

        // 1. Handle State
        String stateId = stateName.replaceAll(RegExp(r'\s+'), '_'); // e.g., "Himachal_Pradesh"
        final stateRef = db.collection('states').doc(stateId);
        batch.set(stateRef, {
          'name': stateName,
          'imageUrl': 'https://images.unsplash.com/photo-1622322062681-79282305596b?q=80&w=2070&auto=format&fit=crop',
        }, SetOptions(merge: true));
        batchCount++;

        // 2. Handle City
        String cityNameClean = cityName.replaceAll(RegExp(r'\s+'), '_');
        String cityId = '${stateId}_$cityNameClean'; // e.g., "Himachal_Pradesh_Una"
        final cityRef = db.collection('cities').doc(cityId);
        batch.set(cityRef, {
          'name': cityName,
          'stateId': stateId,
        }, SetOptions(merge: true));
        batchCount++;

        // 3. Handle Stop
        String stopNameClean = stopName.replaceAll(RegExp(r'\s+'), '_');
        String stopId = '${cityId}_$stopNameClean'; // e.g., "Himachal_Pradesh_Una_Haroli"
        final stopRef = db.collection('stops').doc(stopId);
        batch.set(stopRef, {
          'name': stopName,
          'cityId': cityId,
          'cityName': cityName,
          'stateName': stateName,
          'searchValue': stopName.toLowerCase(),
        }, SetOptions(merge: true));
        batchCount++;

        processedRows++;

        // Commit batch if it reaches 450 items (limit is 500)
        if (batchCount >= 450) {
          setState(() {
            status = 'Committing batch... ($processedRows / $totalRows)';
            progress = processedRows / totalRows;
          });
          await batch.commit();
          batch = db.batch();
          batchCount = 0;
        }

        if (processedRows % 10 == 0) {
          setState(() {
            status = 'Processing: $processedRows / $totalRows';
            progress = processedRows / totalRows;
          });
        }
      }

      // Final batch commit
      if (batchCount > 0) {
        await batch.commit();
      }

      setState(() {
        status = 'Bulk upload completed successfully! ($processedRows records)';
        progress = 1.0;
        isCompleted = true;
      });
    } catch (e) {
      setState(() => status = 'Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!isCompleted && !status.startsWith('Error')) ...[
                const CircularProgressIndicator(color: Colors.blueAccent),
                const SizedBox(height: 32),
              ],
              Text(
                status,
                style: const TextStyle(color: Colors.white, fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              LinearProgressIndicator(
                value: progress,
                color: Colors.blueAccent,
                backgroundColor: Colors.white10,
              ),
              if (isCompleted) ...[
                const SizedBox(height: 32),
                const Icon(Icons.check_circle, color: Colors.green, size: 64),
                const SizedBox(height: 16),
                const Text(
                  'Your database is now updated with the large dataset.',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => SystemNavigator.pop(),
                  child: const Text('Exit'),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
