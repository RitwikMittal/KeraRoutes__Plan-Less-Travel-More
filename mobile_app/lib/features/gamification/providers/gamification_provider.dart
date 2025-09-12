// mobile_app/lib/features/gamification/providers/gamification_provider.dart
import 'package:flutter/foundation.dart';
import '../../../core/services/api_service.dart';

class GamificationProvider with ChangeNotifier {
  int _points = 0;
  List<String> _badges = [];
  bool _isLoading = false;
  String? _error;

  int get points => _points;
  List<String> get badges => _badges;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadUserPoints() async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.getUserPoints();
      
      if (response['success']) {
        _points = response['data']['points'] ?? 0;
        _setLoading(false);
      } else {
        _setError(response['error'] ?? 'Failed to load points');
        _setLoading(false);
      }
    } catch (e) {
      _setError('Failed to load points: ${e.toString()}');
      _setLoading(false);
    }
  }

  Future<void> loadUserBadges() async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.getUserBadges();
      
      if (response['success']) {
        _badges = List<String>.from(response['data']['badges'] ?? []);
        _setLoading(false);
      } else {
        _setError(response['error'] ?? 'Failed to load badges');
        _setLoading(false);
      }
    } catch (e) {
      _setError('Failed to load badges: ${e.toString()}');
      _setLoading(false);
    }
  }

  void addPoints(int pointsToAdd) {
    _points += pointsToAdd;
    notifyListeners();
  }

  void addBadge(String badge) {
    if (!_badges.contains(badge)) {
      _badges.add(badge);
      notifyListeners();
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
