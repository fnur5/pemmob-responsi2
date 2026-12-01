import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/geo_location.dart';

/// Lapisan Local Storage (SharedPreferences).
/// Menyimpan: lokasi favorit, riwayat pencarian, dan lokasi terakhir dipilih.
class StorageService {
  static const _favoritesKey = 'favorites';
  static const _historyKey = 'history';
  static const _lastLocationKey = 'last_location';

  Future<List<GeoLocation>> loadFavorites() => _loadList(_favoritesKey);
  Future<void> saveFavorites(List<GeoLocation> list) =>
      _saveList(_favoritesKey, list);

  Future<List<GeoLocation>> loadHistory() => _loadList(_historyKey);
  Future<void> saveHistory(List<GeoLocation> list) =>
      _saveList(_historyKey, list);

  Future<GeoLocation?> loadLastLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_lastLocationKey);
    if (raw == null) return null;
    try {
      return GeoLocation.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLastLocation(GeoLocation location) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastLocationKey, jsonEncode(location.toJson()));
  }

  Future<List<GeoLocation>> _loadList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(key) ?? [];
    final result = <GeoLocation>[];
    for (final item in raw) {
      try {
        result.add(GeoLocation.fromJson(jsonDecode(item) as Map<String, dynamic>));
      } catch (_) {
        // Lewati data rusak.
      }
    }
    return result;
  }

  Future<void> _saveList(String key, List<GeoLocation> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      key,
      list.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }
}
