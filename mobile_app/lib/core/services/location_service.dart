// mobile_app/lib/core/services/location_service.dart
import 'package:geolocator/geolocator.dart';
// import 'package:permission_handler/permission_handler.dart';

class LocationService {
  static Future<void> initialize() async {
    await requestLocationPermission();
  }
  
  static Future<bool> requestLocationPermission() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Location services are not enabled, show dialog to user
        print('Location services are disabled.');
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          // Permissions are denied, show dialog to user
          print('Location permissions are denied');
          return false;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        // Permissions are denied forever, show dialog to go to settings
        print('Location permissions are permanently denied, we cannot request permissions.');
        return false;
      } 

      // Permissions are granted
      return true;
    } catch (e) {
      print('Error requesting location permission: $e');
      return false;
    }
  }
  
  static Future<Position?> getCurrentLocation() async {
    try {
      bool hasPermission = await requestLocationPermission();
      if (!hasPermission) return null;
      
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (e) {
      print('Error getting current location: $e');
      return null;
    }
  }
  
  static Stream<Position> getLocationStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    );
  }

  static Future<double> distanceBetween(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) async {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }
}
// // mobile_app/lib/core/services/location_service.dart
// import 'dart:async';
// import 'dart:io';
// import 'package:flutter/foundation.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:permission_handler/permission_handler.dart';

// class LocationService {
//   static const String _tag = 'LocationService';
//   static LocationService? _instance;
//   static LocationService get instance => _instance ??= LocationService._();
  
//   LocationService._();
  
//   // Stream controller for location updates
//   StreamController<Position>? _locationController;
//   StreamSubscription<Position>? _locationSubscription;
  
//   // Current location cache
//   Position? _currentPosition;
//   DateTime? _lastLocationUpdate;
  
//   // Configuration
//   static const Duration _locationCacheTimeout = Duration(minutes: 5);
//   static const LocationAccuracy _defaultAccuracy = LocationAccuracy.high;
//   static const int _distanceFilter = 10; // meters
  
//   /// Initialize the location service
//   static Future<void> initialize() async {
//     try {
//       await instance._requestPermissions();
//       if (kDebugMode) {
//         print('$_tag: Location service initialized successfully');
//       }
//     } catch (e) {
//       if (kDebugMode) {
//         print('$_tag: Failed to initialize location service: $e');
//       }
//       rethrow;
//     }
//   }
  
//   /// Request location permissions
//   Future<bool> _requestPermissions() async {
//     // Check if location services are enabled
//     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (!serviceEnabled) {
//       throw LocationException('Location services are disabled');
//     }
    
//     // Check location permission
//     LocationPermission permission = await Geolocator.checkPermission();
    
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//       if (permission == LocationPermission.denied) {
//         throw LocationException('Location permissions are denied');
//       }
//     }
    
//     if (permission == LocationPermission.deniedForever) {
//       throw LocationException('Location permissions are permanently denied');
//     }
    
//     // For precise location on Android
//     if (Platform.isAndroid) {
//       final precisePermission = await Permission.location.request();
//       if (!precisePermission.isGranted) {
//         if (kDebugMode) {
//           print('$_tag: Precise location permission not granted');
//         }
//       }
//     }
    
//     return true;
//   }
  
//   /// Get current location with caching
//   Future<Position> getCurrentLocation({
//     LocationAccuracy accuracy = _defaultAccuracy,
//     bool forceRefresh = false,
//   }) async {
//     // Return cached location if valid and not forcing refresh
//     if (!forceRefresh && 
//         _currentPosition != null && 
//         _lastLocationUpdate != null &&
//         DateTime.now().difference(_lastLocationUpdate!) < _locationCacheTimeout) {
//       return _currentPosition!;
//     }
    
//     try {
//       await _requestPermissions();
      
//       final position = await Geolocator.getCurrentPosition(
//         desiredAccuracy: accuracy,
//         timeLimit: const Duration(seconds: 15),
//       );
      
//       _currentPosition = position;
//       _lastLocationUpdate = DateTime.now();
      
//       if (kDebugMode) {
//         print('$_tag: Location updated - Lat: ${position.latitude}, Lng: ${position.longitude}');
//       }
      
//       return position;
//     } catch (e) {
//       if (kDebugMode) {
//         print('$_tag: Error getting current location: $e');
//       }
//       rethrow;
//     }
//   }
  
//   /// Start continuous location tracking
//   Stream<Position> startLocationTracking({
//     LocationAccuracy accuracy = _defaultAccuracy,
//     int distanceFilter = _distanceFilter,
//   }) {
//     if (_locationController != null && !_locationController!.isClosed) {
//       return _locationController!.stream;
//     }
    
//     _locationController = StreamController<Position>.broadcast();
    
//     _requestPermissions().then((_) {
//       final locationSettings = LocationSettings(
//         accuracy: accuracy,
//         distanceFilter: distanceFilter,
//       );
      
//       _locationSubscription = Geolocator.getPositionStream(
//         locationSettings: locationSettings,
//       ).listen(
//         (Position position) {
//           _currentPosition = position;
//           _lastLocationUpdate = DateTime.now();
          
//           if (!_locationController!.isClosed) {
//             _locationController!.add(position);
//           }
          
//           if (kDebugMode) {
//             print('$_tag: Location stream update - Lat: ${position.latitude}, Lng: ${position.longitude}');
//           }
//         },
//         onError: (error) {
//           if (kDebugMode) {
//             print('$_tag: Location stream error: $error');
//           }
//           if (!_locationController!.isClosed) {
//             _locationController!.addError(error);
//           }
//         },
//       );
//     }).catchError((error) {
//       if (kDebugMode) {
//         print('$_tag: Failed to start location tracking: $error');
//       }
//       if (!_locationController!.isClosed) {
//         _locationController!.addError(error);
//       }
//     });
    
//     return _locationController!.stream;
//   }
  
//   /// Stop location tracking
//   void stopLocationTracking() {
//     _locationSubscription?.cancel();
//     _locationSubscription = null;
    
//     if (_locationController != null && !_locationController!.isClosed) {
//       _locationController!.close();
//     }
//     _locationController = null;
    
//     if (kDebugMode) {
//       print('$_tag: Location tracking stopped');
//     }
//   }
  
//   /// Calculate distance between two positions in meters
//   double calculateDistance(Position from, Position to) {
//     return Geolocator.distanceBetween(
//       from.latitude,
//       from.longitude,
//       to.latitude,
//       to.longitude,
//     );
//   }
  
//   /// Calculate bearing between two positions in degrees
//   double calculateBearing(Position from, Position to) {
//     return Geolocator.bearingBetween(
//       from.latitude,
//       from.longitude,
//       to.latitude,
//       to.longitude,
//     );
//   }
  
//   /// Check if location permissions are granted
//   Future<bool> hasLocationPermission() async {
//     try {
//       final permission = await Geolocator.checkPermission();
//       return permission == LocationPermission.always || 
//              permission == LocationPermission.whileInUse;
//     } catch (e) {
//       if (kDebugMode) {
//         print('$_tag: Error checking location permission: $e');
//       }
//       return false;
//     }
//   }
  
//   /// Open app settings for permission management
//   Future<void> openAppSettings() async {
//     await Geolocator.openAppSettings();
//   }
  
//   /// Open location settings
//   Future<void> openLocationSettings() async {
//     await Geolocator.openLocationSettings();
//   }
  
//   /// Get last known position
//   Future<Position?> getLastKnownPosition() async {
//     try {
//       return await Geolocator.getLastKnownPosition();
//     } catch (e) {
//       if (kDebugMode) {
//         print('$_tag: Error getting last known position: $e');
//       }
//       return null;
//     }
//   }
  
//   /// Check if location services are enabled
//   Future<bool> isLocationServiceEnabled() async {
//     return await Geolocator.isLocationServiceEnabled();
//   }
  
//   /// Get current cached position
//   Position? get currentPosition => _currentPosition;
  
//   /// Get last location update time
//   DateTime? get lastLocationUpdate => _lastLocationUpdate;
  
//   /// Check if location is being tracked
//   bool get isTracking => _locationSubscription != null;
  
//   /// Dispose resources
//   void dispose() {
//     stopLocationTracking();
//     _currentPosition = null;
//     _lastLocationUpdate = null;
//   }
// }

// /// Custom exception for location-related errors
// class LocationException implements Exception {
//   final String message;
//   const LocationException(this.message);
  
//   @override
//   String toString() => 'LocationException: $message';
// }

// /// Location accuracy presets for different use cases
// class LocationAccuracyPresets {
//   static const LocationAccuracy highAccuracy = LocationAccuracy.best;
//   static const LocationAccuracy mediumAccuracy = LocationAccuracy.high;
//   static const LocationAccuracy lowAccuracy = LocationAccuracy.medium;
//   static const LocationAccuracy batteryOptimized = LocationAccuracy.low;
// }

// /// Location tracking configuration
// class LocationTrackingConfig {
//   final LocationAccuracy accuracy;
//   final int distanceFilter;
//   final Duration updateInterval;
  
//   const LocationTrackingConfig({
//     this.accuracy = LocationAccuracy.high,
//     this.distanceFilter = 10,
//     this.updateInterval = const Duration(seconds: 5),
//   });
  
//   // Predefined configurations
//   static const LocationTrackingConfig precise = LocationTrackingConfig(
//     accuracy: LocationAccuracy.best,
//     distanceFilter: 5,
//     updateInterval: Duration(seconds: 3),
//   );
  
//   static const LocationTrackingConfig balanced = LocationTrackingConfig(
//     accuracy: LocationAccuracy.high,
//     distanceFilter: 10,
//     updateInterval: Duration(seconds: 5),
//   );
  
//   static const LocationTrackingConfig batteryOptimized = LocationTrackingConfig(
//     accuracy: LocationAccuracy.medium,
//     distanceFilter: 20,
//     updateInterval: Duration(seconds: 10),
//   );
// }
