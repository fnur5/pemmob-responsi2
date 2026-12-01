import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/geo_location.dart';
import '../viewmodels/location_viewmodel.dart';
import '../viewmodels/weather_viewmodel.dart';

/// Search / Location Screen.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    if (value.trim().isEmpty) {
      context.read<LocationViewModel>().clearResults();
      setState(() {});
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 500), () {
      context.read<LocationViewModel>().search(value);
    });
    setState(() {});
  }

  void _select(GeoLocation loc) {
    context.read<WeatherViewModel>().selectLocation(loc);
    context.read<LocationViewModel>().addToHistory(loc);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LocationViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Cari Lokasi')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              onSubmitted: (v) => vm.search(v),
              decoration: InputDecoration(
                hintText: 'Cari nama kota...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          vm.clearResults();
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),
          Expanded(child: _buildContent(vm)),
        ],
      ),
    );
  }

  Widget _buildContent(LocationViewModel vm) {
    if (_controller.text.trim().isEmpty) {
      return _FavoritesAndHistory(vm: vm, onSelect: _select);
    }

    switch (vm.searchState) {
      case ViewState.loading:
        return const Center(child: CircularProgressIndicator());
      case ViewState.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(vm.errorMessage, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => vm.search(_controller.text),
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        );
      case ViewState.idle:
        return const SizedBox.shrink();
      case ViewState.success:
        if (vm.results.isEmpty) {
          return Center(
            child: Text('Kota "${vm.lastQuery}" tidak ditemukan.'),
          );
        }
        return ListView.builder(
          itemCount: vm.results.length,
          itemBuilder: (context, i) {
            final loc = vm.results[i];
            return _LocationTile(
              location: loc,
              isFavorite: vm.isFavorite(loc),
              onTap: () => _select(loc),
              onToggleFavorite: () => vm.toggleFavorite(loc),
            );
          },
        );
    }
  }
}

class _FavoritesAndHistory extends StatelessWidget {
  final LocationViewModel vm;
  final void Function(GeoLocation) onSelect;

  const _FavoritesAndHistory({required this.vm, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (vm.favorites.isEmpty && vm.history.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Ketik nama kota untuk mulai mencari.\n'
            'Lokasi favorit dan riwayat pencarian akan muncul di sini.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView(
      children: [
        if (vm.favorites.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text('Favorit', style: theme.textTheme.titleMedium),
          ),
          ...vm.favorites.map(
            (loc) => _LocationTile(
              location: loc,
              isFavorite: true,
              onTap: () => onSelect(loc),
              onToggleFavorite: () => vm.toggleFavorite(loc),
            ),
          ),
        ],
        if (vm.history.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text('Riwayat pencarian',
                      style: theme.textTheme.titleMedium),
                ),
                TextButton(
                  onPressed: vm.clearHistory,
                  child: const Text('Hapus'),
                ),
              ],
            ),
          ),
          ...vm.history.map(
            (loc) => _LocationTile(
              location: loc,
              isFavorite: vm.isFavorite(loc),
              leadingIcon: Icons.history,
              onTap: () => onSelect(loc),
              onToggleFavorite: () => vm.toggleFavorite(loc),
            ),
          ),
        ],
      ],
    );
  }
}

class _LocationTile extends StatelessWidget {
  final GeoLocation location;
  final bool isFavorite;
  final IconData leadingIcon;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const _LocationTile({
    required this.location,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    this.leadingIcon = Icons.location_on_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      if (location.admin1 != null && location.admin1!.isNotEmpty)
        location.admin1!,
      if (location.country.isNotEmpty) location.country,
    ].join(', ');

    return ListTile(
      leading: Icon(leadingIcon),
      title: Text(location.name),
      subtitle: subtitle.isEmpty ? null : Text(subtitle),
      trailing: IconButton(
        tooltip: isFavorite ? 'Hapus dari favorit' : 'Simpan ke favorit',
        icon: Icon(
          isFavorite ? Icons.star : Icons.star_border,
          color: isFavorite ? Colors.amber : null,
        ),
        onPressed: onToggleFavorite,
      ),
      onTap: onTap,
    );
  }
}
