import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(const MaterialApp(
    home: SeedingStatusPage(),
    debugShowCheckedModeBanner: false,
  ));
}

class SeedingStatusPage extends StatefulWidget {
  const SeedingStatusPage({super.key});

  @override
  State<SeedingStatusPage> createState() => _SeedingStatusPageState();
}

class _SeedingStatusPageState extends State<SeedingStatusPage> {
  String status = 'Initializing Firebase...';
  bool isCompleted = false;

  @override
  void initState() {
    super.initState();
    startSeeding();
  }

  Future<void> startSeeding() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      
      final db = FirebaseFirestore.instance;

      // Clear existing data
      await clearCollection(db, 'states');
      await clearCollection(db, 'cities');
      await clearCollection(db, 'stops');
      await clearCollection(db, 'routes');

      setState(() => status = 'Adding States...');
      
      final haryanaRef = db.collection('states').doc('Haryana');
      await haryanaRef.set({
        'name': 'Haryana',
        'imageUrl': 'https://images.unsplash.com/photo-1622322062681-79282305596b?q=80&w=2070&auto=format&fit=crop',
      });

      final hpRef = db.collection('states').doc('Himachal_Pradesh');
      await hpRef.set({
        'name': 'Himachal Pradesh',
        'imageUrl': 'https://images.unsplash.com/photo-1581791534721-e599df4417f7?q=80&w=1965&auto=format&fit=crop',
      });

      setState(() => status = 'Adding Cities...');
      
      final gurugramRef = db.collection('cities').doc('Haryana_Gurugram');
      await gurugramRef.set({
        'name': 'Gurugram',
        'stateId': 'Haryana',
      });

      final unaRef = db.collection('cities').doc('Himachal_Pradesh_Una');
      await unaRef.set({
        'name': 'Una',
        'stateId': 'Himachal_Pradesh',
      });

      final chandigarhRef = db.collection('cities').doc('Chandigarh_City');
      await chandigarhRef.set({
        'name': 'Chandigarh',
        'stateId': 'Chandigarh', // Note: Chandigarh is a union territory
      });

      setState(() => status = 'Adding Stops...');
      
      final cyberHubStop = db.collection('stops').doc('Haryana_Gurugram_CyberHub');
      await cyberHubStop.set({
        'name': 'Cyber Hub',
        'cityId': 'Haryana_Gurugram',
        'cityName': 'Gurugram',
        'stateName': 'Haryana',
        'searchValue': 'cyber hub',
      });

      final sector43Stop = db.collection('stops').doc('Chandigarh_City_ISBT_43');
      await sector43Stop.set({
        'name': 'ISBT Sector 43',
        'cityId': 'Chandigarh_City',
        'cityName': 'Chandigarh',
        'stateName': 'Punjab/Haryana',
        'searchValue': 'isbt sector 43',
      });

      final haroliStop = db.collection('stops').doc('Himachal_Pradesh_Una_Haroli');
      await haroliStop.set({
        'name': 'Haroli',
        'cityId': 'Himachal_Pradesh_Una',
        'cityName': 'Una',
        'stateName': 'Himachal Pradesh',
        'searchValue': 'haroli',
      });

      setState(() => status = 'Adding Routes...');
      
      await db.collection('routes').add({
        'busName': 'Haryana Roadways',
        'busType': 'Express',
        'duration': '3h 15m',
        'price': '₹240',
        'tags': ['Fastest', 'AC'],
        'stopIds': ['Haryana_Gurugram_CyberHub', 'Chandigarh_City_ISBT_43'],
        'stopDetails': [
          {'stopId': 'Haryana_Gurugram_CyberHub', 'time': '08:30 AM', 'priceFromStart': 0},
          {'stopId': 'Chandigarh_City_ISBT_43', 'time': '11:45 AM', 'priceFromStart': 240},
        ],
      });

      await db.collection('routes').add({
        'busName': 'Himachal Roadways',
        'busType': 'Ordinary',
        'duration': '3h 45m',
        'price': '₹185',
        'tags': ['Daily'],
        'stopIds': ['Himachal_Pradesh_Una_Haroli', 'Chandigarh_City_ISBT_43'],
        'stopDetails': [
          {'stopId': 'Himachal_Pradesh_Una_Haroli', 'time': '09:00 AM', 'priceFromStart': 0},
          {'stopId': 'Chandigarh_City_ISBT_43', 'time': '12:45 PM', 'priceFromStart': 185},
        ],
      });

      setState(() {
        status = 'Data seeding completed successfully!';
        isCompleted = true;
      });
    } catch (e) {
      setState(() => status = 'Error: $e');
    }
  }

  Future<void> clearCollection(FirebaseFirestore db, String collectionName) async {
    final snapshot = await db.collection(collectionName).get();
    final batch = db.batch();
    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isCompleted && !status.startsWith('Error'))
              const CircularProgressIndicator(color: Colors.blueAccent),
            const SizedBox(height: 24),
            Text(
              status,
              style: const TextStyle(color: Colors.white, fontSize: 18),
              textAlign: TextAlign.center,
            ),
            if (isCompleted) ...[
              const SizedBox(height: 24),
              const Icon(Icons.check_circle, color: Colors.green, size: 64),
              const SizedBox(height: 16),
              const Text(
                'You can now close this tab and run the main app.',
                style: TextStyle(color: Colors.white70),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
