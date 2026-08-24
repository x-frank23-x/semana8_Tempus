import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/time_theme.dart';
import '../data/database_helper.dart';
import '../models/weather_location.dart';
import '../widgets/location_card.dart';
import 'add_location_screen.dart';
import 'location_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late TimeTheme _theme;
  late Timer _clockTimer;
  List<WeatherLocation> _locations = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _theme = TimeTheme.fromDateTime(DateTime.now());
    // Recalcula el tema cada minuto para que la app cruce de un momento
    // del dia a otro sin que el usuario tenga que reabrirla.
    _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      final fresh = TimeTheme.fromDateTime(DateTime.now());
      if (fresh.period != _theme.period) {
        setState(() => _theme = fresh);
      }
    });
    _loadLocations();
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    super.dispose();
  }

  Future<void> _loadLocations() async {
    setState(() => _loading = true);
    final locations = await DatabaseHelper.instance.getAllLocations();
    setState(() {
      _locations = locations;
      _loading = false;
    });
  }

  Future<void> _deleteLocation(WeatherLocation location) async {
    await DatabaseHelper.instance.deleteLocation(location.id!);
    setState(() => _locations.removeWhere((l) => l.id == location.id));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${location.city} eliminada')),
    );
  }

  Future<void> _goToAddLocation() async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AddLocationScreen()),
    );
    if (added == true) _loadLocations();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _theme.gradient,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(now),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _theme.accent,
        onPressed: _goToAddLocation,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader(DateTime now) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(_theme.icon, color: _theme.onBackground, size: 34),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _theme.greeting,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: _theme.onBackground,
                  ),
                ),
                Text(
                  '${_theme.label} · ${DateFormat("EEEE d 'de' MMMM, HH:mm", 'es').format(now)}',
                  style: TextStyle(
                    fontSize: 13,
                    color: _theme.onBackground.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return Center(
        child: CircularProgressIndicator(color: _theme.onBackground),
      );
    }
    if (_locations.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.location_off_outlined,
                  size: 48, color: _theme.onBackground.withOpacity(0.6)),
              const SizedBox(height: 12),
              Text(
                'Aún no has agregado ninguna ubicación.\nToca el botón + para buscar una ciudad.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _theme.onBackground.withOpacity(0.8)),
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadLocations,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
        itemCount: _locations.length,
        itemBuilder: (context, index) {
          final location = _locations[index];
          return LocationCard(
            location: location,
            theme: _theme,
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LocationDetailScreen(
                    location: location,
                    theme: _theme,
                  ),
                ),
              );
            },
            onDelete: () => _deleteLocation(location),
          );
        },
      ),
    );
  }
}
