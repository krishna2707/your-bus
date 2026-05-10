import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bus_data_models.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Fetch all states
  Stream<List<BusState>> getStates() {
    return _db.collection('states').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => BusState.fromFirestore(doc.id, doc.data())).toList());
  }

  // Fetch cities for a specific state
  Stream<List<City>> getCities(String stateId) {
    return _db.collection('cities').where('stateId', isEqualTo: stateId).snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => City.fromFirestore(doc.id, doc.data())).toList());
  }

  // Search for routes matching source and destination stops
  Future<List<BusRoute>> searchRoutes(String sourceStopId, String destinationStopId) async {
    try {
      // Find all routes that pass through the source stop
      final snapshot = await _db.collection('routes')
          .where('stopIds', arrayContains: sourceStopId)
          .get();

      List<BusRoute> allMatchingRoutes = snapshot.docs
          .map((doc) => BusRoute.fromFirestore(doc.id, doc.data()))
          .toList();

      // Filter: Destination must be in the list AND come AFTER source
      return allMatchingRoutes.where((route) {
        int sourceIndex = route.stopIds.indexOf(sourceStopId);
        int destIndex = route.stopIds.indexOf(destinationStopId);
        
        return destIndex != -1 && destIndex > sourceIndex;
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // Search for locations (bus stops) using Firestore-side prefix query (efficient for 20k+ records)
  Future<List<BusStop>> searchLocations(String query) async {
    if (query.isEmpty) return [];
    
    final lowercaseQuery = query.toLowerCase();

    try {
      // Use Firestore range query for efficient prefix matching
      // searchValue must be >= query AND <= query + high-value char
      final snapshot = await _db.collection('stops')
          .where('searchValue', isGreaterThanOrEqualTo: lowercaseQuery)
          .where('searchValue', isLessThanOrEqualTo: '$lowercaseQuery\uf8ff')
          .limit(20)
          .get();

      return snapshot.docs.map((doc) => BusStop.fromFirestore(doc.id, doc.data())).toList();
    } catch (e) {
      // Fallback or log error
      return [];
    }
  }
}
