import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:csv/csv.dart';
import '../firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(const MaterialApp(
    home: RouteUploadStatusPage(),
    debugShowCheckedModeBanner: false,
  ));
}

class RouteUploadStatusPage extends StatefulWidget {
  const RouteUploadStatusPage({super.key});

  @override
  State<RouteUploadStatusPage> createState() => _RouteUploadStatusPageState();
}

class _RouteUploadStatusPageState extends State<RouteUploadStatusPage> {
  String status = 'Initializing Firebase...';
  double progress = 0;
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
    startRouteUpload();
  }

  Future<void> startRouteUpload() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      
      final db = FirebaseFirestore.instance;

      setState(() => status = 'Reading routes CSV...');
      final csvData = await rootBundle.loadString('sample_routes.csv');
      List<List<dynamic>> rows = const CsvToListConverter().convert(csvData);

      if (rows.isEmpty || rows.length <= 1) {
        throw 'CSV file is empty or missing headers.';
      }

      rows.removeAt(0); // Remove header
      int totalRows = rows.length;
      int processedRows = 0;

      WriteBatch batch = db.batch();
      int batchCount = 0;

      for (var row in rows) {
        if (row.length < 6) continue;

        String busName = row[0].toString().trim();
        String busType = row[1].toString().trim();
        String duration = row[2].toString().trim();
        String fullPrice = row[3].toString().trim();
        List<String> tags = row[4].toString().split(';').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        String sequenceStr = row[5].toString().trim();

        if (busName.isEmpty || sequenceStr.isEmpty) continue;

        addLog('Processing $busName ($busType)...');

        // Parse Sequence: StopName:CityName:Time:PriceIncrement|...
        List<String> stopSegments = sequenceStr.split('|');
        List<String> stopIds = [];
        List<Map<String, dynamic>> stopDetails = [];

        for (var segment in stopSegments) {
          List<String> parts = segment.split(':');
          if (parts.length < 5) continue;

          String stopName = parts[0].trim();
          String cityName = parts[1].trim();
          String stateName = parts[2].trim();
          String time = parts[3].trim();
          double price = double.tryParse(parts[4].trim()) ?? 0;

          // Construct ID based on our convention: State_City_Stop
          String stateId = stateName.replaceAll(RegExp(r'\s+'), '_');
          String cityId = '${stateId}_${cityName.replaceAll(RegExp(r'\s+'), '_')}';
          String stopId = '${cityId}_${stopName.replaceAll(RegExp(r'\s+'), '_')}';

          // Fast verify stop exists
          final stopDoc = await db.collection('stops').doc(stopId).get();

          if (!stopDoc.exists) {
            addLog('  WARNING: Stop "$stopName" (ID: $stopId) not found. Skipping segment.');
            continue;
          }

          stopIds.add(stopId);
          stopDetails.add({
            'stopId': stopId,
            'time': time,
            'priceFromStart': price,
          });
        }

        if (stopIds.length < 2) {
          addLog('  ERROR: Route needs at least 2 valid stops. Skipping $busName.');
          continue;
        }

        final routeRef = db.collection('routes').doc();
        batch.set(routeRef, {
          'busName': busName,
          'busType': busType,
          'duration': duration,
          'price': '₹$fullPrice',
          'tags': tags,
          'stopIds': stopIds,
          'stopDetails': stopDetails,
        });
        batchCount++;
        processedRows++;

        if (batchCount >= 450) {
          setState(() {
            status = 'Committing batch... ($processedRows / $totalRows)';
            progress = processedRows / totalRows;
          });
          await batch.commit();
          batch = db.batch();
          batchCount = 0;
        }

        setState(() {
          status = 'Uploading: $processedRows / $totalRows';
          progress = processedRows / totalRows;
        });
      }

      if (batchCount > 0) {
        await batch.commit();
      }

      setState(() {
        status = 'Route upload completed successfully! ($processedRows routes)';
        progress = 1.0;
        isCompleted = true;
      });
      addLog('Finished.');

    } catch (e) {
      setState(() => status = 'Error: $e');
      addLog('Error: $e');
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
              Text(
                status,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              LinearProgressIndicator(
                value: progress,
                color: Colors.blueAccent,
                backgroundColor: Colors.white10,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(8)),
                  child: ListView.builder(
                    itemCount: logs.length,
                    itemBuilder: (context, index) => Text(
                      logs[index],
                      style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontFamily: 'monospace'),
                    ),
                  ),
                ),
              ),
              if (isCompleted) ...[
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
