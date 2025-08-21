import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  StreamController<Position>? _locationController;
  Position? _currentPosition;
  bool _isTracking = false;

  // Current location getter
  Position? get currentPosition => _currentPosition;
  bool get isTracking => _isTracking;

  // Stream for real-time location updates
  Stream<Position>? get locationStream => _locationController?.stream;

  /// Request location permissions
  Future<bool> requestLocationPermission() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled.');
      }

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied, we cannot request permissions.');
      }

      return true;
    } catch (e) {
      print('Location permission error: $e');
      return false;
    }
  }

  /// Get current location once
  Future<Position?> getCurrentLocation() async {
    try {
      bool hasPermission = await requestLocationPermission();
      if (!hasPermission) return null;

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      ).timeout(
        const Duration(seconds: 20),
        onTimeout: () async {
          print('Location timeout, trying with lower accuracy');
          return await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.medium,
            timeLimit: const Duration(seconds: 10),
          );
        },
      );

      _currentPosition = position;
      return position;
    } catch (e) {
      print('Error getting current location: $e');
      
      // Try to get last known position as fallback
      try {
        Position? lastPosition = await Geolocator.getLastKnownPosition();
        if (lastPosition != null) {
          print('Using last known position as fallback');
          _currentPosition = lastPosition;
          return lastPosition;
        }
      } catch (fallbackError) {
        print('Fallback location error: $fallbackError');
      }
      
      return null;
    }
  }

  /// Start continuous location tracking
  Future<bool> startLocationTracking() async {
    try {
      if (_isTracking) return true;

      bool hasPermission = await requestLocationPermission();
      if (!hasPermission) return false;

      _locationController = StreamController<Position>.broadcast();
      _isTracking = true;

      // Get initial position
      Position? initialPosition = await getCurrentLocation();
      if (initialPosition != null) {
        _locationController?.add(initialPosition);
      }

      // Start listening to position changes
      const LocationSettings locationSettings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Update every 10 meters
        timeLimit: Duration(seconds: 30),
      );

      Geolocator.getPositionStream(locationSettings: locationSettings)
          .listen(
        (Position position) {
          _currentPosition = position;
          _locationController?.add(position);
        },
        onError: (e) {
          print('Location tracking error: $e');
        },
      );

      return true;
    } catch (e) {
      print('Error starting location tracking: $e');
      return false;
    }
  }

  /// Stop location tracking
  void stopLocationTracking() {
    _isTracking = false;
    _locationController?.close();
    _locationController = null;
  }

  /// Calculate distance between two points in meters
  double calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }

  /// Calculate bearing between two points
  double calculateBearing(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    return Geolocator.bearingBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }

  /// Get address from coordinates (reverse geocoding)
  Future<String?> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        return '${place.street}, ${place.subLocality}, ${place.locality}, ${place.administrativeArea} ${place.postalCode}';
      }
    } catch (e) {
      print('Error getting address from coordinates: $e');
    }
    return null;
  }

  /// Get coordinates from address (forward geocoding)
  Future<Position?> getCoordinatesFromAddress(String address) async {
    try {
      List<Location> locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        Location location = locations[0];
        return Position(
          latitude: location.latitude,
          longitude: location.longitude,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        );
      }
    } catch (e) {
      print('Error getting coordinates from address: $e');
    }
    return null;
  }

  /// Format distance for display
  String formatDistance(double distanceInMeters) {
    if (distanceInMeters < 1000) {
      return '${distanceInMeters.round()} m';
    } else {
      double distanceInKm = distanceInMeters / 1000;
      return '${distanceInKm.toStringAsFixed(1)} km';
    }
  }

  /// Estimate travel time (rough calculation)
  String estimateTravelTime(double distanceInMeters, {double speedKmh = 30}) {
    double distanceInKm = distanceInMeters / 1000;
    double timeInHours = distanceInKm / speedKmh;
    int timeInMinutes = (timeInHours * 60).round();
    
    if (timeInMinutes < 60) {
      return '$timeInMinutes min';
    } else {
      int hours = timeInMinutes ~/ 60;
      int minutes = timeInMinutes % 60;
      return '${hours}h ${minutes}m';
    }
  }

  /// Dispose resources
  void dispose() {
    stopLocationTracking();
  }
} 