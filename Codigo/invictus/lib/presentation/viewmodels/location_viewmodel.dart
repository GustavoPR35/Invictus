import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:invictus/core/services/location_service.dart';
import 'package:invictus/core/services/places_service.dart';
import 'package:invictus/core/models/place_model.dart';

class LocationViewModel extends ChangeNotifier {
  final LocationService _locationService;
  final PlacesService _placesService;
  LocationViewModel(this._locationService, this._placesService) {
    checkInitialPermission();
  }
  // --- REGRAS DE QUALIDADE ---
  static const double _minRating = 3.5;
  static const int _minRatingCount = 2;
  // --- ESTADO DA LOCALIZAÇÃO ---
  Position? _currentPosition;
  Position? get currentPosition => _currentPosition;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool _permissionGranted = false;
  bool get permissionGranted => _permissionGranted;
  // --- ESTADO DOS LOCAIS ---
  List<PlaceModel> _nearbyGyms = [];
  List<PlaceModel> get nearbyGyms => _nearbyGyms;
  // --- ESTADO DE ERRO ---
  String _errorMessage = '';
  String get errorMessage => _errorMessage;
  bool _showOpenLocationSettingsButton = false;
  bool get showOpenLocationSettingsButton => _showOpenLocationSettingsButton;
  bool _showOpenAppSettingsButton = false;
  bool get showOpenAppSettingsButton => _showOpenAppSettingsButton;

  void clearData() {
    _nearbyGyms = [];
    _errorMessage = '';
  }

  Future<void> checkInitialPermission() async {
    _isLoading = true;
    notifyListeners();
    try {
      final serviceEnabled = await _locationService.isServiceEnabled();
      if (!serviceEnabled) {
        _permissionGranted = false;
        throw LocationServiceDisabledException();
      }

      final permission = await _locationService.checkPermission();
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        _permissionGranted = true;
        await findNearbyPlaces();
      } else {
        _permissionGranted = false;
        if (permission == LocationPermission.deniedForever) {
          _errorMessage = 'Permissão negada permanentemente.';
          _showOpenAppSettingsButton = true;
        }
      }
    } catch (e) {
      if (e is LocationServiceDisabledException) {
        _errorMessage = 'O serviço de localização (GPS) está desligado.';
        _showOpenLocationSettingsButton = true;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> findNearbyPlaces() async {
    _isLoading = true;
    _errorMessage = '';
    _showOpenLocationSettingsButton = false;
    _showOpenAppSettingsButton = false;
    _nearbyGyms = [];
    notifyListeners();
    try {
      _currentPosition = await _locationService.getCurrentPosition();
      _permissionGranted = true;
      notifyListeners();
      List<PlaceModel> rawGymsList = await _placesService.findNearbyGyms(
        _currentPosition!,
      );
      List<PlaceModel> gyms = rawGymsList.where((gym) {
        final bool hasGoodRating = (gym.rating ?? 0.0) >= _minRating;
        final bool hasEnoughRatings =
            (gym.userRatingsTotal ?? 0) >= _minRatingCount;
        return hasGoodRating && hasEnoughRatings;
      }).toList();

      for (var gym in gyms) {
        gym.distanceInMeters = Geolocator.distanceBetween(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
          gym.lat,
          gym.lng,
        );
      }
      gyms.sort((a, b) => a.distanceInMeters!.compareTo(b.distanceInMeters!));
      _nearbyGyms = gyms;
    } on LocationServiceDisabledException {
      _errorMessage = 'O serviço de localização (GPS) está desligado.';
      _showOpenLocationSettingsButton = true;
      _permissionGranted = false;
    } on PermissionDeniedException catch (e) {
      _errorMessage = 'A permissão de localização foi negada.';
      _showOpenAppSettingsButton = true;
      _permissionGranted = false;
    } catch (e) {
      _errorMessage = 'Ocorreu um erro ao buscar locais. $e';
      _permissionGranted = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
