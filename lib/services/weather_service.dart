import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/geo_location.dart';
import '../models/weather_data.dart';

/// Exception sederhana agar pesan error mudah ditampilkan di UI.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

/// Lapisan networking: semua HTTP GET ke Open-Meteo ada di sini.
class WeatherService {
  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  static const _timeout = Duration(seconds: 15);

  /// Geocoding API: cari kota berdasarkan nama.
  /// Mengembalikan list kosong bila tidak ada hasil.
  Future<List<GeoLocation>> searchCity(String query) async {
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': query,
      'count': '10',
      'language': 'id',
      'format': 'json',
    });

    final json = await _getJson(uri);
    final results = json['results'] as List<dynamic>?;
    if (results == null) return [];
    return results
        .map((e) => GeoLocation.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Forecast API: cuaca terkini + perkiraan 7 hari.
  Future<WeatherData> getWeather(double latitude, double longitude) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,'
          'precipitation,weather_code,wind_speed_10m',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min,'
          'precipitation_probability_max',
      'timezone': 'auto',
      'forecast_days': '7',
    });

    final json = await _getJson(uri);
    return WeatherData.fromJson(json);
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode != 200) {
        throw ApiException('Server mengembalikan status ${response.statusCode}.');
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on SocketException {
      throw ApiException('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw ApiException('Permintaan terlalu lama. Coba lagi.');
    } on http.ClientException {
      throw ApiException('Tidak ada koneksi internet.');
    } on FormatException {
      throw ApiException('Format data dari server tidak valid.');
    }
  }
}
