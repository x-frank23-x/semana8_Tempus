import 'package:flutter/material.dart';

import '../core/time_theme.dart';
import '../data/database_helper.dart';
import '../data/weather_api_service.dart';

class AddLocationScreen extends StatefulWidget {
  const AddLocationScreen({super.key});

  @override
  State<AddLocationScreen> createState() => _AddLocationScreenState();
}

class _AddLocationScreenState extends State<AddLocationScreen> {
  final _controller = TextEditingController();
  final _api = WeatherApiService();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final city = _controller.text.trim();
    if (city.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final weather = await _api.fetchCurrentWeatherByCity(city);
      final exists = await DatabaseHelper.instance
          .cityAlreadySaved(weather.city, weather.country);
      await DatabaseHelper.instance.upsertLocation(weather);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(exists
              ? '${weather.city} actualizada'
              : '${weather.city} agregada'),
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = TimeTheme.fromDateTime(DateTime.now());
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
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: theme.onBackground),
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                    Text(
                      'Agregar ubicación',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: theme.onBackground,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Material(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _search(),
                    style: TextStyle(color: theme.onBackground),
                    decoration: InputDecoration(
                      hintText: 'Nombre de la ciudad (ej. Bogotá)',
                      hintStyle: TextStyle(color: theme.onBackground.withOpacity(0.5)),
                      prefixIcon: Icon(Icons.search, color: theme.onBackground),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_error != null)
                  Text(
                    _error!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _search,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Buscar y guardar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
