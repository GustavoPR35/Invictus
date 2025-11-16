import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<bool> isServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  Future<bool> _handlePermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw LocationServiceDisabledException();
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw PermissionDeniedException("Permissão negada");
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw PermissionDeniedException("Permissão negada permanentemente");
    }

    return true;
  }

  Future<Position> getCurrentPosition() async {
    try {
      await _handlePermission();
      final LocationSettings locationSettings = LocationSettings(
        accuracy: LocationAccuracy.best,
      );
      return await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      );
    } catch (e) {
      rethrow;
    }
  }
}
