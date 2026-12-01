# Pemrograman Mobile Responsi 2

Aplikasi cuaca berbasis Flutter (Dart) yang mengambil data dari Open-Meteo (Forecast API + Geocoding API)

> Nama: Faiz Zumar Nur Kamaludin — NIM: H1D024110

## Screenshot

| Home | Search |
|---|---|
| ![Home](screenshots/home.png) | ![Search](screenshots/search.png) |

## Fitur

- Cuaca terkini: nama kota, kondisi cuaca, suhu, suhu terasa, kelembapan, kecepatan angin, curah hujan, peluang hujan.
- Perkiraan cuaca 7 hari ke depan (suhu maks/min, kondisi, peluang hujan).
- Pencarian kota berdasarkan nama (request nyata ke Geocoding API, dengan debounce).
- Favorit dan riwayat pencarian tersimpan di local storage, tampil kembali saat aplikasi dibuka.
- Lokasi terakhir yang dipilih diingat saat aplikasi dibuka kembali.
- Penanganan state loading, data kosong, dan error (tanpa internet, timeout, status non-200).
- Pull-to-refresh, Material 3, tema terang/gelap otomatis.

## Struktur Aplikasi

```
lib/
├── main.dart                       # Entry point, MultiProvider, MaterialApp
├── models/
│   ├── geo_location.dart           # Model lokasi (Geocoding API)
│   └── weather_data.dart           # Model cuaca (CurrentWeather, DailyForecast, WeatherData)
├── services/
│   ├── weather_service.dart        # HTTP GET ke Open-Meteo
│   └── storage_service.dart        # SharedPreferences (favorit, riwayat, lokasi terakhir)
├── viewmodels/
│   ├── weather_viewmodel.dart      # State Home Screen
│   └── location_viewmodel.dart     # State Search Screen (hasil, favorit, riwayat)
├── views/
│   ├── home_screen.dart            # Home / Weather Screen
│   └── search_screen.dart          # Search / Location Screen
├── theme/app_theme.dart            # Theme Material 3 & typography
└── utils/weather_code.dart         # weather_code -> deskripsi & ikon
```

## Implementasi API

Dua endpoint, keduanya dengan metode **GET** (`package:http`), respons JSON diubah menjadi model Dart lewat `fromJson`.

1. **Geocoding** — `https://geocoding-api.open-meteo.com/v1/search?name=<kota>&count=10&language=id`
   Hasil (`results`) dipetakan ke `GeoLocation`. Bila `results` tidak ada, daftar kosong dan UI menampilkan "kota tidak ditemukan".
2. **Forecast** — `https://api.open-meteo.com/v1/forecast`
   Parameter: `latitude`, `longitude`, `timezone=auto`,
   `current=temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,weather_code,wind_speed_10m`,
   `daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max`.

## Cara Menjalankan

```bash
flutter create .
flutter pub get
flutter run
```
