/// Cuaca saat ini (field `current` dari Forecast API).
class CurrentWeather {
  final double temperature;
  final double apparentTemperature;
  final int humidity;
  final double precipitation;
  final int weatherCode;
  final double windSpeed;

  const CurrentWeather({
    required this.temperature,
    required this.apparentTemperature,
    required this.humidity,
    required this.precipitation,
    required this.weatherCode,
    required this.windSpeed,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      temperature: (json['temperature_2m'] as num?)?.toDouble() ?? 0,
      apparentTemperature:
          (json['apparent_temperature'] as num?)?.toDouble() ?? 0,
      humidity: (json['relative_humidity_2m'] as num?)?.toInt() ?? 0,
      precipitation: (json['precipitation'] as num?)?.toDouble() ?? 0,
      weatherCode: (json['weather_code'] as num?)?.toInt() ?? 0,
      windSpeed: (json['wind_speed_10m'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// Perkiraan satu hari (field `daily` dari Forecast API).
class DailyForecast {
  final DateTime date;
  final int weatherCode;
  final double maxTemp;
  final double minTemp;
  final int rainProbability;

  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.maxTemp,
    required this.minTemp,
    required this.rainProbability,
  });
}

/// Gabungan seluruh data cuaca untuk satu lokasi.
class WeatherData {
  final CurrentWeather current;
  final List<DailyForecast> daily;

  const WeatherData({required this.current, required this.daily});

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final current =
        CurrentWeather.fromJson(json['current'] as Map<String, dynamic>);

    final d = json['daily'] as Map<String, dynamic>;
    final dates = (d['time'] as List).cast<String>();
    final codes = d['weather_code'] as List;
    final maxs = d['temperature_2m_max'] as List;
    final mins = d['temperature_2m_min'] as List;
    final probs = d['precipitation_probability_max'] as List;

    final daily = List<DailyForecast>.generate(dates.length, (i) {
      return DailyForecast(
        date: DateTime.parse(dates[i]),
        weatherCode: (codes[i] as num?)?.toInt() ?? 0,
        maxTemp: (maxs[i] as num?)?.toDouble() ?? 0,
        minTemp: (mins[i] as num?)?.toDouble() ?? 0,
        rainProbability: (probs[i] as num?)?.toInt() ?? 0,
      );
    });

    return WeatherData(current: current, daily: daily);
  }
}
