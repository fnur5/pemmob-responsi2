import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/weather_data.dart';
import '../utils/weather_code.dart';
import '../viewmodels/weather_viewmodel.dart';
import 'search_screen.dart';

/// Home / Weather Screen.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WeatherViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          vm.location?.name ?? 'Cuaca',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        actions: [
          IconButton(
            tooltip: 'Cari kota',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
        ],
      ),
      body: _buildBody(context, vm),
    );
  }

  Widget _buildBody(BuildContext context, WeatherViewModel vm) {
    final weather = vm.weather;

    if (weather != null) {
      return RefreshIndicator(
        onRefresh: vm.loadWeather,
        child: _WeatherContent(vm: vm, weather: weather),
      );
    }

    switch (vm.state) {
      case ViewState.loading:
      case ViewState.idle:
        return const Center(child: CircularProgressIndicator());
      case ViewState.error:
        return _ErrorView(
          message: vm.errorMessage ?? 'Terjadi kesalahan.',
          onRetry: vm.loadWeather,
        );
      case ViewState.success:
        return const Center(child: Text('Data cuaca kosong.'));
    }
  }
}

class _WeatherContent extends StatelessWidget {
  final WeatherViewModel vm;
  final WeatherData weather;

  const _WeatherContent({required this.vm, required this.weather});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = weather.current;
    final today = weather.daily.isNotEmpty ? weather.daily.first : null;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        if (vm.state == ViewState.loading)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: LinearProgressIndicator(),
          ),
        if (vm.state == ViewState.error)
          Card(
            color: theme.colorScheme.errorContainer,
            child: ListTile(
              leading: Icon(Icons.error_outline,
                  color: theme.colorScheme.onErrorContainer),
              title: Text(
                vm.errorMessage ?? 'Gagal memperbarui data.',
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
            ),
          ),
        Text(
          vm.location?.displayName ?? '',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Icon(
          WeatherCode.icon(current.weatherCode),
          size: 96,
          color: theme.colorScheme.primary,
        ),
        Text(
          '${current.temperature.round()}°C',
          textAlign: TextAlign.center,
          style: theme.textTheme.displayLarge,
        ),
        Text(
          WeatherCode.description(current.weatherCode),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        if (today != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Maks ${today.maxTemp.round()}°  •  Min ${today.minTemp.round()}°',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        const SizedBox(height: 24),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.2,
          children: [
            _InfoTile(
              icon: Icons.thermostat,
              label: 'Terasa seperti',
              value: '${current.apparentTemperature.round()}°C',
            ),
            _InfoTile(
              icon: Icons.water_drop_outlined,
              label: 'Kelembapan',
              value: '${current.humidity}%',
            ),
            _InfoTile(
              icon: Icons.air,
              label: 'Kecepatan angin',
              value: '${current.windSpeed.toStringAsFixed(1)} km/j',
            ),
            _InfoTile(
              icon: Icons.umbrella_outlined,
              label: 'Peluang hujan',
              value: '${today?.rainProbability ?? 0}%',
            ),
            _InfoTile(
              icon: Icons.grain,
              label: 'Curah hujan',
              value: '${current.precipitation.toStringAsFixed(1)} mm',
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text('Perkiraan beberapa hari ke depan',
            style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (weather.daily.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: Text('Data perkiraan kosong.')),
          )
        else
          ...weather.daily.map((d) => _DailyTile(forecast: d)),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelMedium),
                Text(value, style: theme.textTheme.titleMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyTile extends StatelessWidget {
  final DailyForecast forecast;

  const _DailyTile({required this.forecast});

  static const _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final d = forecast.date;
    final label = '${_days[d.weekday - 1]}, ${d.day}/${d.month}';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(label, style: theme.textTheme.bodyLarge),
          ),
          Icon(WeatherCode.icon(forecast.weatherCode),
              color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              WeatherCode.description(forecast.weatherCode),
              style: theme.textTheme.bodyMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(Icons.water_drop_outlined,
              size: 14, color: theme.colorScheme.secondary),
          Text(' ${forecast.rainProbability}%',
              style: theme.textTheme.labelMedium),
          const SizedBox(width: 12),
          Text(
            '${forecast.maxTemp.round()}° / ${forecast.minTemp.round()}°',
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off,
                size: 64, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
