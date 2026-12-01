import 'package:flutter/foundation.dart';

import '../models/geo_location.dart';
import '../services/storage_service.dart';
import '../services/weather_service.dart';
import 'weather_viewmodel.dart';

/// ViewModel untuk Search / Location Screen.
/// Mengelola pencarian kota, daftar favorit, dan riwayat pencarian.
class LocationViewModel extends ChangeNotifier {
  final WeatherService _service;
  final StorageService _storage;

  LocationViewModel(this._service, this._storage);

  static const _maxHistory = 10;

  ViewState _searchState = ViewState.idle;
  List<GeoLocation> _results = [];
  List<GeoLocation> _favorites = [];
  List<GeoLocation> _history = [];
  String _errorMessage = '';
  String _lastQuery = '';

  ViewState get searchState => _searchState;
  List<GeoLocation> get results => _results;
  List<GeoLocation> get favorites => _favorites;
  List<GeoLocation> get history => _history;
  String get errorMessage => _errorMessage;
  String get lastQuery => _lastQuery;

  Future<void> init() async {
    _favorites = await _storage.loadFavorites();
    _history = await _storage.loadHistory();
    notifyListeners();
  }

  /// Request ke Geocoding API berdasarkan nama kota.
  Future<void> search(String query) async {
    final q = query.trim();
    _lastQuery = q;
    if (q.isEmpty) {
      clearResults();
      return;
    }

    _searchState = ViewState.loading;
    notifyListeners();

    try {
      final data = await _service.searchCity(q);
      // Abaikan hasil lama bila pengguna sudah mengetik query lain.
      if (q != _lastQuery) return;
      _results = data;
      _searchState = ViewState.success;
    } on ApiException catch (e) {
      if (q != _lastQuery) return;
      _errorMessage = e.message;
      _searchState = ViewState.error;
    } catch (_) {
      if (q != _lastQuery) return;
      _errorMessage = 'Terjadi kesalahan saat mencari kota.';
      _searchState = ViewState.error;
    }
    notifyListeners();
  }

  void clearResults() {
    _results = [];
    _searchState = ViewState.idle;
    notifyListeners();
  }

  bool isFavorite(GeoLocation loc) => _favorites.contains(loc);

  Future<void> toggleFavorite(GeoLocation loc) async {
    if (isFavorite(loc)) {
      _favorites = _favorites.where((e) => e != loc).toList();
    } else {
      _favorites = [loc, ..._favorites];
    }
    notifyListeners();
    await _storage.saveFavorites(_favorites);
  }

  Future<void> addToHistory(GeoLocation loc) async {
    _history = [loc, ..._history.where((e) => e != loc)]
        .take(_maxHistory)
        .toList();
    notifyListeners();
    await _storage.saveHistory(_history);
  }

  Future<void> clearHistory() async {
    _history = [];
    notifyListeners();
    await _storage.saveHistory(_history);
  }
}
