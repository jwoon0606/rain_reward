import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  Future<bool> requestLocationPermission() async {
    PermissionStatus permission = await Permission.locationWhenInUse.request();
    return permission == PermissionStatus.granted;
  }

  Future<Position?> getCurrentLocation() async {
    bool hasPermission = await requestLocationPermission();
    if (!hasPermission) {
      return null;
    }

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      return position;
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }

  Future<bool> isLocationNearRecent(
    double newLat,
    double newLon,
    List<Position> recentLocations,
    double maxDistanceKm,
  ) async {
    for (Position recentPos in recentLocations) {
      double distance = Geolocator.distanceBetween(
        newLat, newLon,
        recentPos.latitude, recentPos.longitude,
      ) / 1000; // Convert to kilometers

      if (distance <= maxDistanceKm) {
        return true;
      }
    }
    return false;
  }
}