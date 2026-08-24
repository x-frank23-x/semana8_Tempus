import 'package:flutter/material.dart';

import '../core/time_theme.dart';
import '../data/weather_api_service.dart';
import '../models/weather_location.dart';

class LocationCard extends StatelessWidget {
  final WeatherLocation location;
  final TimeTheme theme;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const LocationCard({
    super.key,
    required this.location,
    required this.theme,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(location.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.85),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Material(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      WeatherApiService.iconUrl(location.iconCode),
                      width: 48,
                      height: 48,
                      errorBuilder: (_, __, ___) =>
                          Icon(theme.icon, size: 32, color: theme.accent),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${location.city}, ${location.country}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: theme.onBackground,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          location.description,
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.onBackground.withOpacity(0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${location.temperature.round()}°',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w300,
                      color: theme.onBackground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
