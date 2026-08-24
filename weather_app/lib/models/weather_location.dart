/// Representa una ubicacion guardada por el usuario junto con la ultima
/// lectura meteorologica obtenida de la API y persistida en SQLite.
class WeatherLocation {
  final int? id;
  final String city;
  final String country;
  final double latitude;
  final double longitude;
  final double temperature;
  final double feelsLike;
  final String description;
  final String iconCode;
  final int humidity;
  final double windSpeed;
  final DateTime updatedAt;

  const WeatherLocation({
    this.id,
    required this.city,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.temperature,
    required this.feelsLike,
    required this.description,
    required this.iconCode,
    required this.humidity,
    required this.windSpeed,
    required this.updatedAt,
  });

  /// Crea la instancia a partir de la respuesta JSON del endpoint
  /// "current weather" de OpenWeatherMap.
  factory WeatherLocation.fromApiJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    final weather = (json['weather'] as List).first as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>? ?? {};
    final coord = json['coord'] as Map<String, dynamic>;

    return WeatherLocation(
      city: json['name'] as String,
      country: (json['sys'] as Map<String, dynamic>?)?['country'] as String? ?? '',
      latitude: (coord['lat'] as num).toDouble(),
      longitude: (coord['lon'] as num).toDouble(),
      temperature: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num).toDouble(),
      description: weather['description'] as String,
      iconCode: weather['icon'] as String,
      humidity: main['humidity'] as int,
      windSpeed: (wind['speed'] as num?)?.toDouble() ?? 0.0,
      updatedAt: DateTime.now(),
    );
  }

  /// Fila lista para insertar/actualizar en la tabla `locations` de SQLite.
  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'city': city,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
      'temperature': temperature,
      'feels_like': feelsLike,
      'description': description,
      'icon_code': iconCode,
      'humidity': humidity,
      'wind_speed': windSpeed,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory WeatherLocation.fromDbMap(Map<String, dynamic> map) {
    return WeatherLocation(
      id: map['id'] as int?,
      city: map['city'] as String,
      country: map['country'] as String,
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
      temperature: map['temperature'] as double,
      feelsLike: map['feels_like'] as double,
      description: map['description'] as String,
      iconCode: map['icon_code'] as String,
      humidity: map['humidity'] as int,
      windSpeed: map['wind_speed'] as double,
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  WeatherLocation copyWith({int? id}) {
    return WeatherLocation(
      id: id ?? this.id,
      city: city,
      country: country,
      latitude: latitude,
      longitude: longitude,
      temperature: temperature,
      feelsLike: feelsLike,
      description: description,
      iconCode: iconCode,
      humidity: humidity,
      windSpeed: windSpeed,
      updatedAt: updatedAt,
    );
  }
}

/// Un punto del pronostico extendido (bloques de 3 horas de la API
/// /forecast de OpenWeatherMap). No se persiste: se consulta en vivo.
class ForecastPoint {
  final DateTime dateTime;
  final double temperature;
  final String description;
  final String iconCode;

  const ForecastPoint({
    required this.dateTime,
    required this.temperature,
    required this.description,
    required this.iconCode,
  });

  factory ForecastPoint.fromApiJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    final weather = (json['weather'] as List).first as Map<String, dynamic>;
    return ForecastPoint(
      dateTime: DateTime.parse(json['dt_txt'] as String),
      temperature: (main['temp'] as num).toDouble(),
      description: weather['description'] as String,
      iconCode: weather['icon'] as String,
    );
  }
}
