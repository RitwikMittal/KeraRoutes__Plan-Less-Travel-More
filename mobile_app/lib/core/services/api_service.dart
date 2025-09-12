// mobile_app/lib/core/services/api_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_endpoints.dart';
import '../models/user_model.dart';
import '../models/trip_model.dart';
import '../models/food_model.dart';

class ApiService {
  static String get baseUrl => ApiEndpoints.baseUrl;
  static String? _authToken;
  
  // Initialize with stored token
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
  }
  
  // Set auth token
  static Future<void> setAuthToken(String token) async {
    _authToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }
  
  // Clear auth token
  static Future<void> clearAuthToken() async {
    _authToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // Test API connection
  static Future<String> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/'),
        headers: _getHeaders(includeAuth: false),
      );
      
      if (response.statusCode == 200) {
        return 'Connected successfully (Status: ${response.statusCode})';
      } else {
        return 'Connection failed (Status: ${response.statusCode})';
      }
    } catch (e) {
      return 'Connection error: ${e.toString()}';
    }
  }
  
  // Get headers with auth token
  static Map<String, String> _getHeaders({bool includeAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
    };
    
    if (includeAuth && _authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    
    return headers;
  }
  
  // Authentication APIs
  static Future<Map<String, dynamic>> register(UserRegistration userData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: _getHeaders(includeAuth: false),
      body: json.encode(userData.toJson()),
    );
    
    return _handleResponse(response);
  }
    static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: 'username=$email&password=$password',
    );
    
    final result = _handleResponse(response);
    if (result['success'] && result['data']['access_token'] != null) {
      await setAuthToken(result['data']['access_token']);
    }
    
    return result;
  }
  
  static Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/auth/me'),
      headers: _getHeaders(),
    );
    
    return _handleResponse(response);
  }
  
  // Trip APIs
  static Future<Map<String, dynamic>> createTrip(TripData tripData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/trips/'),
      headers: _getHeaders(),
      body: json.encode(tripData.toJson()),
    );
    
    return _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> getUserTrips({int skip = 0, int limit = 10}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/trips/?skip=$skip&limit=$limit'),
      headers: _getHeaders(),
    );
    
    return _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> uploadReceipt(File imageFile) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/api/trips/upload-receipt'),
    );
    
    request.headers.addAll(_getHeaders());
    request.files.add(await http.MultipartFile.fromPath(
      'file',
      imageFile.path,
    ));
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    
    return _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> getPersonalTripAnalytics({int days = 30}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/trips/analytics/personal?days=$days'),
      headers: _getHeaders(),
    );
    
    return _handleResponse(response);
  }
  
  // Food APIs
  static Future<Map<String, dynamic>> createFoodEntry(FoodConsumption foodData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/food/'),
      headers: _getHeaders(),
      body: json.encode(foodData.toJson()),
    );
    
    return _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> getUserFoodEntries({int skip = 0, int limit = 20, int? days}) async {
    String url = '$baseUrl/api/food/?skip=$skip&limit=$limit';
    if (days != null) {
      url += '&days=$days';
    }
    
    final response = await http.get(
      Uri.parse(url),
      headers: _getHeaders(),
    );
    
    return _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> uploadFoodBill(File imageFile) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/api/food/upload-bill'),
    );
    
    request.headers.addAll(_getHeaders());
    request.files.add(await http.MultipartFile.fromPath(
      'file',
      imageFile.path,
    ));
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    
    return _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> uploadFoodPhoto(File imageFile) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/api/food/upload-food-photo'),
    );
    
    request.headers.addAll(_getHeaders());
    request.files.add(await http.MultipartFile.fromPath(
      'file',
      imageFile.path,
    ));
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    
    return _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> getFoodRecommendations(double lat, double lng, {String? cuisineType, double? budgetMax}) async {
    String url = '$baseUrl/api/food/recommendations/nearby?lat=$lat&lng=$lng';
    if (cuisineType != null) url += '&cuisine_type=$cuisineType';
    if (budgetMax != null) url += '&budget_max=$budgetMax';
    
    final response = await http.get(
      Uri.parse(url),
      headers: _getHeaders(),
    );
    
    return _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> getPersonalFoodAnalytics({int days = 30}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/food/analytics/personal?days=$days'),
      headers: _getHeaders(),
    );
    
    return _handleResponse(response);
  }
  
  // Gamification APIs
  static Future<Map<String, dynamic>> getUserPoints() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/gamification/points'),
      headers: _getHeaders(),
    );
    
    return _handleResponse(response);
  }
  
  static Future<Map<String, dynamic>> getUserBadges() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/gamification/badges'),
      headers: _getHeaders(),
    );
    
    return _handleResponse(response);
  }
  
  // Helper method to handle HTTP responses
  static Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final Map<String, dynamic> data = json.decode(response.body);
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {
          'success': true,
          'data': data,
          'statusCode': response.statusCode,
        };
      } else {
        return {
          'success': false,
          'error': data['detail'] ?? 'Unknown error occurred',
          'statusCode': response.statusCode,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to parse response: ${e.toString()}',
        'statusCode': response.statusCode,
      };
    }
  }
}