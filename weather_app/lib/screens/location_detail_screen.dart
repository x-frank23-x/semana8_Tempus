import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/time_theme.dart';
import '../data/weather_api_service.dart';
import '../models/weather_location.dart';

class LocationDetailScreen extends StatefulWidget {
  final WeatherLocation location;
  final TimeTheme theme;

  const LocationDetailScreen({
    super.key,
    required this.location,
    required this.theme,
  });

  @override
  State<LocationDetailScreen> createState() => _LocationDetailScreenState();
}

class _LocationDetailScreenState extends State<LocationDetailScreen> {
  final _api = WeatherApiService();
  List<ForecastPoint> _forecast = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadForecast();
  }

  Future<void> _loadForecast() async {
    try {
      final forecast = await _api.fetchForecast(
        lat: widget.location.latitude,
        lon: widget.location.longitude,
      );
      setState(() {
        _forecast = forecast;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final location = widget.location;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: theme.gradient,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(theme, location),
              _buildCurrentWeather(theme, location),
              const SizedBox(height: 12),
              Expanded(child: _buildForecastList(theme)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(TimeTheme theme, WeatherLocation location) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: theme.onBackground),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Text(
              '${location.city}, ${location.country}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: theme.onBackground,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentWeather(TimeTheme theme, WeatherLocation location) {
    return Column(
      children: [
        Image.network(
          WeatherApiService.iconUrl(location.iconCode),
          width: 96,
          height: 96,
          errorBuilder: (_, __, ___) =>
              Icon(theme.icon, size: 72, color: theme.accent),
        ),
        Text(
          '${location.temperature.round()}°C',
          style: TextStyle(
            fontSize: 56,
            fontWeight: FontWeight.w200,
            color: theme.onBackground,
          ),
        ),
        Text(
          location.description,
          style: TextStyle(fontSize: 16, color: theme.onBackground.withOpacity(0.85)),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _statChip(theme, Icons.thermostat, 'Sensación ${location.feelsLike.round()}°'),
            const SizedBox(width: 10),
            _statChip(theme, Icons.water_drop_outlined, 'Humedad ${location.humidity}%'),
            const SizedBox(width: 10),
            _statChip(theme, Icons.air, '${location.windSpeed.toStringAsFixed(1)} m/s'),
          ],
        ),
      ],
    );
  }

  Widget _statChip(TimeTheme theme, IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.onBackground),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 12, color: theme.onBackground)),
        ],
      ),
    );
  }

  Widget _buildForecastList(TimeTheme theme) {
    if (_loading) {
      return Center(child: CircularProgressIndicator(color: theme.onBackground));
    }
    if (_error != null) {
      return Center(
        child: Text(_error!, style: TextStyle(color: theme.onBackground)),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Text(
            'Pronóstico',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: theme.onBackground,
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              itemCount: _forecast.length,
              separatorBuilder: (_, __) => Divider(
                color: theme.onBackground.withOpacity(0.1),
                height: 1,
              ),
              itemBuilder: (context, index) {
                final point = _forecast[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 90,
                        child: Text(
                          DateFormat("EEE HH:mm", 'es').format(point.dateTime),
                          style: TextStyle(color: theme.onBackground.withOpacity(0.8)),
                        ),
                      ),
                      Image.network(
                        WeatherApiService.iconUrl(point.iconCode),
                        width: 32,
                        height: 32,
                        errorBuilder: (_, __, ___) => const SizedBox(width: 32),
                      ),
                      Expanded(
                        child: Text(
                          point.description,
                          style: TextStyle(color: theme.onBackground.withOpacity(0.85)),
                        ),
                      ),
                      Text(
                        '${point.temperature.round()}°',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: theme.onBackground,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
