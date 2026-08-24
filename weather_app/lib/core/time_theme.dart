import 'package:flutter/material.dart';

/// Los cuatro momentos del dia que determinan la apariencia de la app.
enum DayPeriod { manana, dia, atardecer, noche }

class TimeTheme {
  final DayPeriod period;
  final String label;
  final String greeting;
  final List<Color> gradient;
  final Color onBackground;
  final Color cardColor;
  final Color accent;
  final IconData icon;

  const TimeTheme._({
    required this.period,
    required this.label,
    required this.greeting,
    required this.gradient,
    required this.onBackground,
    required this.cardColor,
    required this.accent,
    required this.icon,
  });

  /// Calcula el periodo del dia a partir de la hora local del dispositivo.
  static DayPeriod periodForHour(int hour) {
    if (hour >= 6 && hour < 12) return DayPeriod.manana;
    if (hour >= 12 && hour < 18) return DayPeriod.dia;
    if (hour >= 18 && hour < 20) return DayPeriod.atardecer;
    return DayPeriod.noche;
  }

  /// Construye el tema correspondiente al momento actual del dia.
  factory TimeTheme.fromDateTime(DateTime now) {
    final period = periodForHour(now.hour);
    switch (period) {
      case DayPeriod.manana:
        return const TimeTheme._(
          period: DayPeriod.manana,
          label: 'Mañana',
          greeting: 'Buenos días',
          gradient: [Color(0xFFFFE8B0), Color(0xFFFFB199), Color(0xFF7FB7DE)],
          onBackground: Color(0xFF3A2E1F),
          cardColor: Color(0xF2FFFFFF),
          accent: Color(0xFFE07A3F),
          icon: Icons.wb_twilight,
        );
      case DayPeriod.dia:
        return const TimeTheme._(
          period: DayPeriod.dia,
          label: 'Día',
          greeting: 'Buenas tardes',
          gradient: [Color(0xFF6DB7F2), Color(0xFF8ED1FC), Color(0xFFDFF3FF)],
          onBackground: Color(0xFF0B2942),
          cardColor: Color(0xF2FFFFFF),
          accent: Color(0xFF1C7293),
          icon: Icons.wb_sunny,
        );
      case DayPeriod.atardecer:
        return const TimeTheme._(
          period: DayPeriod.atardecer,
          label: 'Atardecer',
          greeting: 'Buen atardecer',
          gradient: [Color(0xFFFF9E5E), Color(0xFFE05C7B), Color(0xFF4B3A78)],
          onBackground: Color(0xFFFFF5EE),
          cardColor: Color(0xE62E2440),
          accent: Color(0xFFFFC48C),
          icon: Icons.wb_shade,
        );
      case DayPeriod.noche:
        return const TimeTheme._(
          period: DayPeriod.noche,
          label: 'Noche',
          greeting: 'Buenas noches',
          gradient: [Color(0xFF0D1333), Color(0xFF1B2557), Color(0xFF2C3E7A)],
          onBackground: Color(0xFFE8ECFF),
          cardColor: Color(0xE61C2450),
          accent: Color(0xFF8FA6FF),
          icon: Icons.nightlight_round,
        );
    }
  }

  bool get isDark => period == DayPeriod.atardecer || period == DayPeriod.noche;
}
