import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:invictus/core/services/location_service.dart';

class LocationViewModel extends ChangeNotifier {
  final LocationService _locationService = LocationService();

  Position? _currentPosition;
  Position? get currentPosition => _currentPosition;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  bool _showOpenLocationSettingsButton = false;
  bool get showOpenLocationSettingsButton => _showOpenLocationSettingsButton;

  bool _showOpenAppSettingsButton = false;
  bool get showOpenAppSettingsButton => _showOpenAppSettingsButton;

  Future<void> fetchCurrentLocation() async {
    _isLoading = true;
    _errorMessage = '';
    _showOpenLocationSettingsButton = false;
    _showOpenAppSettingsButton = false;
    notifyListeners();

    try {
      _currentPosition = await _locationService.getCurrentPosition();
    } on LocationServiceDisabledException {
      _errorMessage = 'O serviço de localização (GPS) está desligado.';
      _showOpenLocationSettingsButton = true;
    } on PermissionDeniedException {
      _errorMessage = 'A permissão de localização foi negada.';
      _showOpenAppSettingsButton = true;
    } catch (e) {
      _errorMessage = 'Ocorreu um erro desconhecido.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
