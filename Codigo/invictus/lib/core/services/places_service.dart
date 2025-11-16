import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';
import 'package:invictus/core/models/place_cache_model.dart';
import 'package:invictus/core/models/place_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PlacesService {
  final String _apiKey = dotenv.env['GOOGLE_PLACES_API_KEY']!;
  final String _baseUrl =
      'https://maps.googleapis.com/maps/api/place/nearbysearch/json';
  static const String _cacheKey = 'gyms_cache_list';
  static const double _cacheDistanceThresholdInMeters = 250;
  static const Duration _cacheMaxAge = Duration(days: 30);

  Future<List<PlaceModel>> findNearbyGyms(Position position) async {
    final prefs = await SharedPreferences.getInstance();
    final List<PlaceCacheModel> cacheList = _loadCacheList(prefs);
    for (final cacheEntry in cacheList) {
      final double distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        cacheEntry.latitude,
        cacheEntry.longitude,
      );
      final Duration cacheAge = DateTime.now().difference(cacheEntry.timestamp);
      final bool isExpired = cacheAge > _cacheMaxAge;
      if (distance < _cacheDistanceThresholdInMeters && !isExpired) {
        print(
          "CACHE HIT! Carregando academias (Dist: ${distance.round()}m, Idade: ${cacheAge.inDays} dias)",
        );
        final List<PlaceModel> cachedGyms = cacheEntry.places;
        for (var place in cachedGyms) {
          if (place.photoReference != null) {
            place.photoUrl =
                'https://maps.googleapis.com/maps/api/place/photo?maxwidth=400&photoreference=${place.photoReference}&key=$_apiKey';
          }
          place.distanceInMeters = Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            place.lat,
            place.lng,
          );
        }
        cachedGyms.sort(
          (a, b) => a.distanceInMeters!.compareTo(b.distanceInMeters!),
        );
        return cachedGyms;
      }
    }
    final List<PlaceModel> apiResults = await _fetchGymsFromApi(position);
    await _saveToCache(prefs, position, apiResults, cacheList);
    return apiResults;
  }

  Future<List<PlaceModel>> _fetchGymsFromApi(Position position) async {
    const int radius = 2000;
    const String placeType = 'gym';
    List<PlaceModel> allGyms = [];
    String url =
        '$_baseUrl?location=${position.latitude},${position.longitude}'
        '&radius=$radius'
        '&type=$placeType'
        '&key=$_apiKey';

    try {
      String? nextPageToken;
      do {
        final response = await http.get(Uri.parse(url));

        if (response.statusCode != 200) {
          throw Exception('Erro na requisição HTTP: ${response.statusCode}');
        }

        final data = json.decode(response.body);
        final status = data['status'] as String;

        if (status == 'OK') {
          final List results = data['results'] as List;
          allGyms.addAll(
            results.map((placeJson) {
              final place = PlaceModel.fromJson(
                placeJson as Map<String, dynamic>,
              );
              if (place.photoReference != null) {
                place.photoUrl =
                    'https://maps.googleapis.com/maps/api/place/photo?maxwidth=400&photoreference=${place.photoReference}&key=$_apiKey';
              }
              return place;
            }),
          );
          nextPageToken = data['next_page_token'] as String?;
          if (nextPageToken != null) {
            url = '$_baseUrl?pagetoken=$nextPageToken&key=$_apiKey';
            await Future.delayed(Duration(seconds: 2));
          }
        } else if (status == 'ZERO_RESULTS') {
          nextPageToken = null;
        } else {
          throw Exception('Erro na API do Google Places: $status');
        }
      } while (nextPageToken != null);
      print(
        "Total de academias encontradas (após paginação): ${allGyms.length}",
      );
      return allGyms;
    } catch (e) {
      print('Erro no PlacesService: $e');
      rethrow;
    }
  }

  List<PlaceCacheModel> _loadCacheList(SharedPreferences prefs) {
    final String? jsonString = prefs.getString(_cacheKey);
    if (jsonString == null) return [];

    try {
      final List<dynamic> jsonData = json.decode(jsonString) as List<dynamic>;
      return jsonData
          .map((item) => PlaceCacheModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print("Erro ao decodificar cache: $e");
      return [];
    }
  }

  Future<void> _saveToCache(
    SharedPreferences prefs,
    Position position,
    List<PlaceModel> apiResults,
    List<PlaceCacheModel> oldCacheList,
  ) async {
    print("Salvando ${apiResults.length} academias no cache.");
    final newEntry = PlaceCacheModel(
      latitude: position.latitude,
      longitude: position.longitude,
      places: apiResults,
      timestamp: DateTime.now(),
    );
    final List<PlaceCacheModel> cleanCacheList = oldCacheList.where((entry) {
      final double distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        entry.latitude,
        entry.longitude,
      );
      return distance > _cacheDistanceThresholdInMeters;
    }).toList();
    cleanCacheList.add(newEntry);
    final List<Map<String, dynamic>> jsonMapList = cleanCacheList
        .map((entry) => entry.toJson())
        .toList();
    final String jsonString = json.encode(jsonMapList);
    await prefs.setString(_cacheKey, jsonString);
  }
}
