// mobile_app/lib/features/food_tracking/providers/food_provider.dart
import 'package:flutter/foundation.dart';
import 'dart:io';
import '../../../core/services/api_service.dart';
import '../../../core/models/food_model.dart';

class FoodProvider with ChangeNotifier {
  List<FoodConsumption> _foodEntries = [];
  bool _isLoading = false;
  String? _error;

  List<FoodConsumption> get foodEntries => _foodEntries;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadUserFoodEntries({int skip = 0, int limit = 20, int? days}) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.getUserFoodEntries(
        skip: skip, 
        limit: limit, 
        days: days
      );
      
      if (response['success']) {
        _foodEntries = (response['data'] as List)
            .map((foodJson) => FoodConsumption.fromJson(foodJson))
            .toList();
        _setLoading(false);
      } else {
        _setError(response['error'] ?? 'Failed to load food entries');
        _setLoading(false);
      }
    } catch (e) {
      _setError('Failed to load food entries: ${e.toString()}');
      _setLoading(false);
    }
  }

  Future<bool> createFoodEntry(FoodConsumption foodData) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.createFoodEntry(foodData);
      
      if (response['success']) {
        final newFood = FoodConsumption.fromJson(response['data']);
        _foodEntries.insert(0, newFood);
        _setLoading(false);
        return true;
      } else {
        _setError(response['error'] ?? 'Failed to create food entry');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to create food entry: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<Map<String, dynamic>?> uploadFoodBill(File imageFile) async {
    try {
      final response = await ApiService.uploadFoodBill(imageFile);
      
      if (response['success']) {
        return response['data'];
      } else {
        _setError(response['error'] ?? 'Failed to upload bill');
        return null;
      }
    } catch (e) {
      _setError('Failed to upload bill: ${e.toString()}');
      return null;
    }
  }

  Future<Map<String, dynamic>?> uploadFoodPhoto(File imageFile) async {
    try {
      final response = await ApiService.uploadFoodPhoto(imageFile);
      
      if (response['success']) {
        return response['data'];
      } else {
        _setError(response['error'] ?? 'Failed to upload photo');
        return null;
      }
    } catch (e) {
      _setError('Failed to upload photo: ${e.toString()}');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getFoodRecommendations(
    double lat, 
    double lng, {
    String? cuisineType,
    double? budgetMax,
  }) async {
    try {
      final response = await ApiService.getFoodRecommendations(
        lat, 
        lng,
        cuisineType: cuisineType,
        budgetMax: budgetMax,
      );
      
      if (response['success']) {
        return List<Map<String, dynamic>>.from(response['data']);
      } else {
        _setError(response['error'] ?? 'Failed to load recommendations');
        return [];
      }
    } catch (e) {
      _setError('Failed to load recommendations: ${e.toString()}');
      return [];
    }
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
