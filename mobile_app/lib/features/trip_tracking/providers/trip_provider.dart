// mobile_app/lib/features/trip_tracking/providers/trip_provider.dart
import 'package:flutter/foundation.dart';
import 'dart:io';
import '../../../core/services/api_service.dart';
import '../../../core/models/trip_model.dart';

class TripProvider with ChangeNotifier {
  List<Trip> _trips = [];
  bool _isLoading = false;
  String? _error;
  Trip? _activeTrip;

  List<Trip> get trips => _trips;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Trip? get activeTrip => _activeTrip;

  Future<void> loadUserTrips({int skip = 0, int limit = 10}) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.getUserTrips(skip: skip, limit: limit);
      
      if (response['success']) {
        _trips = (response['data'] as List)
            .map((tripJson) => Trip.fromJson(tripJson))
            .toList();
        _setLoading(false);
      } else {
        _setError(response['error'] ?? 'Failed to load trips');
        _setLoading(false);
      }
    } catch (e) {
      _setError('Failed to load trips: ${e.toString()}');
      _setLoading(false);
    }
  }

  Future<bool> createTrip(TripData tripData) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.createTrip(tripData);
      
      if (response['success']) {
        final newTrip = Trip.fromJson(response['data']);
        _trips.insert(0, newTrip);
        _setLoading(false);
        return true;
      } else {
        _setError(response['error'] ?? 'Failed to create trip');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to create trip: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<Map<String, dynamic>?> uploadReceipt(File imageFile) async {
    try {
      final response = await ApiService.uploadReceipt(imageFile);
      
      if (response['success']) {
        return response['data'];
      } else {
        _setError(response['error'] ?? 'Failed to upload receipt');
        return null;
      }
    } catch (e) {
      _setError('Failed to upload receipt: ${e.toString()}');
      return null;
    }
  }

  Future<Map<String, dynamic>?> getPersonalAnalytics({int days = 30}) async {
    try {
      final response = await ApiService.getPersonalTripAnalytics(days: days);
      
      if (response['success']) {
        return response['data'];
      } else {
        _setError(response['error'] ?? 'Failed to load analytics');
        return null;
      }
    } catch (e) {
      _setError('Failed to load analytics: ${e.toString()}');
      return null;
    }
  }

  void setActiveTrip(Trip? trip) {
    _activeTrip = trip;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
}
