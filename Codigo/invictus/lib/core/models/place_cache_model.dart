import 'package:invictus/core/models/place_model.dart';

class PlaceCacheModel {
  final double latitude;
  final double longitude;
  final List<PlaceModel> places;
  final DateTime timestamp;

  PlaceCacheModel({
    required this.latitude,
    required this.longitude,
    required this.places,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'places': places.map((p) => p.toCacheJson()).toList(),
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory PlaceCacheModel.fromJson(Map<String, dynamic> json) {
    return PlaceCacheModel(
      latitude: json['latitude'] as double,
      longitude: json['longitude'] as double,
      places: (json['places'] as List)
          .map((p) => PlaceModel.fromCacheJson(p as Map<String, dynamic>))
          .toList(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
