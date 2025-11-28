class PlaceModel {
  final String id;
  final String name;
  final String vicinity;
  final double lat;
  final double lng;
  double? distanceInMeters;
  final String? photoReference;
  String? photoUrl;
  final double? rating;
  final int? userRatingsTotal;

  PlaceModel({
    required this.id,
    required this.name,
    required this.vicinity,
    required this.lat,
    required this.lng,
    this.distanceInMeters,
    this.photoReference,
    this.photoUrl,
    this.rating,
    this.userRatingsTotal,
  });

  String get distanceInKm {
    if (distanceInMeters == null) return '';
    if (distanceInMeters! < 1000) {
      return '${distanceInMeters!.toStringAsFixed(0)} m';
    } else {
      return '${(distanceInMeters! / 1000).toStringAsFixed(1)} km';
    }
  }

  Map<String, dynamic> toCacheJson() {
    return {
      'id': id,
      'name': name,
      'vicinity': vicinity,
      'lat': lat,
      'lng': lng,
      'photoReference': photoReference,
      'rating': rating,
      'userRatingsTotal': userRatingsTotal,
    };
  }

  factory PlaceModel.fromCacheJson(Map<String, dynamic> json) {
    return PlaceModel(
      id: json['id'],
      name: json['name'],
      vicinity: json['vicinity'],
      lat: json['lat'],
      lng: json['lng'],
      photoReference: json['photoReference'],
      rating: json['rating'],
      userRatingsTotal: json['userRatingsTotal'],
    );
  }

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    String? photoRef;
    if (json['photos'] != null && (json['photos'] as List).isNotEmpty) {
      photoRef =
          (json['photos'][0] as Map<String, dynamic>)['photo_reference']
              as String?;
    }
    return PlaceModel(
      id: json['place_id'] ?? 'missing_id',
      name: json['name'] ?? 'Local sem nome',
      vicinity: json['vicinity'] ?? 'Endereço não disponível',
      lat: json['geometry']['location']['lat'] as double,
      lng: json['geometry']['location']['lng'] as double,
      photoReference: photoRef,
      rating: double.tryParse(json['rating']?.toString() ?? '0.0'),
      userRatingsTotal: int.tryParse(
        json['user_ratings_total']?.toString() ?? '0',
      ),
    );
  }
}
