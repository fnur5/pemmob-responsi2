import 'package:flutter/material.dart';

/// Pemetaan WMO weather_code (Open-Meteo) ke deskripsi Indonesia dan ikon.
class WeatherCode {
  static String description(int code) {
    switch (code) {
      case 0:
        return 'Cerah';
      case 1:
        return 'Cerah berawan';
      case 2:
        return 'Berawan sebagian';
      case 3:
        return 'Berawan';
      case 45:
      case 48:
        return 'Berkabut';
      case 51:
      case 53:
      case 55:
      case 56:
      case 57:
        return 'Gerimis';
      case 61:
      case 63:
      case 65:
      case 66:
      case 67:
        return 'Hujan';
      case 71:
      case 73:
      case 75:
      case 77:
      case 85:
      case 86:
        return 'Salju';
      case 80:
      case 81:
      case 82:
        return 'Hujan deras';
      case 95:
        return 'Badai petir';
      case 96:
      case 99:
        return 'Badai petir dan es';
      default:
        return 'Tidak diketahui';
    }
  }

  static IconData icon(int code) {
    switch (code) {
      case 0:
        return Icons.wb_sunny;
      case 1:
      case 2:
        return Icons.wb_cloudy_outlined;
      case 3:
        return Icons.cloud;
      case 45:
      case 48:
        return Icons.blur_on;
      case 51:
      case 53:
      case 55:
      case 56:
      case 57:
        return Icons.grain;
      case 61:
      case 63:
      case 65:
      case 66:
      case 67:
      case 80:
      case 81:
      case 82:
        return Icons.water_drop;
      case 71:
      case 73:
      case 75:
      case 77:
      case 85:
      case 86:
        return Icons.ac_unit;
      case 95:
      case 96:
      case 99:
        return Icons.thunderstorm;
      default:
        return Icons.help_outline;
    }
  }
}
