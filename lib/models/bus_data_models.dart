class BusState {
  final String id;
  final String name;
  final String imageUrl;

  BusState({required this.id, required this.name, required this.imageUrl});

  factory BusState.fromFirestore(String id, Map<String, dynamic> data) {
    return BusState(
      id: id,
      name: data['name'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
    );
  }
}

class City {
  final String id;
  final String name;
  final String stateId;

  City({required this.id, required this.name, required this.stateId});

  factory City.fromFirestore(String id, Map<String, dynamic> data) {
    return City(
      id: id,
      name: data['name'] ?? '',
      stateId: data['stateId'] ?? '',
    );
  }
}

class BusRoute {
  final String id;
  final String busName;
  final String busType;
  final String duration; // Total duration
  final String price;    // Base/Full price
  final List<String> tags;
  final List<String> stopIds; // Ordered list for Firestore search
  final List<Map<String, dynamic>> stopDetails; // Details (stopId, time, priceFromStart)

  BusRoute({
    required this.id,
    required this.busName,
    required this.busType,
    required this.duration,
    required this.price,
    required this.tags,
    required this.stopIds,
    required this.stopDetails,
  });

  factory BusRoute.fromFirestore(String id, Map<String, dynamic> data) {
    return BusRoute(
      id: id,
      busName: data['busName'] ?? '',
      busType: data['busType'] ?? '',
      duration: data['duration'] ?? '',
      price: data['price'] ?? '',
      tags: List<String>.from(data['tags'] ?? []),
      stopIds: List<String>.from(data['stopIds'] ?? []),
      stopDetails: List<Map<String, dynamic>>.from(data['stopDetails'] ?? []),
    );
  }
}

class BusStop {
  final String id;
  final String name;
  final String cityId;
  final String cityName;
  final String stateName;

  BusStop({
    required this.id,
    required this.name,
    required this.cityId,
    required this.cityName,
    required this.stateName,
  });

  String get fullLocation => '$name, $cityName, $stateName';

  factory BusStop.fromFirestore(String id, Map<String, dynamic> data) {
    return BusStop(
      id: id,
      name: data['name'] ?? '',
      cityId: data['cityId'] ?? '',
      cityName: data['cityName'] ?? '',
      stateName: data['stateName'] ?? '',
    );
  }
}
