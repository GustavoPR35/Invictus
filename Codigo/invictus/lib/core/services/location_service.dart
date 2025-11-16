import 'package:geolocator/geolocator.dart';

class LocationService {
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
      return await Geolocator.getCurrentPosition();
    } catch (e) {
      rethrow;
    }
  }
}
