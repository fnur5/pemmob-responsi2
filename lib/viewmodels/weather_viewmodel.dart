import 'package:flutter/foundation.dart';

import '../models/geo_location.dart';
import '../models/weather_data.dart';
import '../services/storage_service.dart';
import '../services/weather_service.dart';

enum ViewState { idle, loading, success, error }

/// ViewModel untuk Home / Weather Screen.
/// Menyimpan state (loading/success/error), lokasi terpilih, dan data cuaca.
class WeatherViewModel extends ChangeNotifier {
  final WeatherService _service;
  final StorageService _storage;

  WeatherViewModel(this._service, this._storage);

  /// Lokasi awal bila belum pernah memilih kota (koordinat saja,
  /// data cuacanya tetap diambil dari API).
  static const _defaultLocation = GeoLocation(
    id: 1642911,
    name: 'Jakarta',
    admin1: 'Jakarta',
    country: 'Indonesia',
    latitude: -6.21462,
    longitude: 106.84513,
  );

  ViewState _state = ViewState.idle;
  GeoLocation? _location;
  WeatherData? _weather;
  String? _errorMessage;

  ViewState get state => _state;
  GeoLocation? get location => _location;
  WeatherData? get weather => _weather;
  String? get errorMessage => _errorMessage;

  /// Dipanggil sekali saat aplikasi dibuka: muat lokasi terakhir dari
  /// local storage lalu ambil cuacanya dari API.
  Future<void> init() async {
    _location = await _storage.loadLastLocation() ?? _defaultLocation;
    await loadWeather();
  }

  Future<void> selectLocation(GeoLocation location) async {
    _location = location;
    _weather = null;
    await _storage.saveLastLocation(location);
    await loadWeather();
  }

  Future<void> loadWeather() async {
    final loc = _location;
    if (loc == null) return;

    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _weather = await _service.getWeather(loc.latitude, loc.longitude);
      _state = ViewState.success;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _state = ViewState.error;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan saat memuat data cuaca.';
      _state = ViewState.error;
    }
    notifyListeners();
  }
}
