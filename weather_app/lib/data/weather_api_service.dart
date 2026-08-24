import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/weather_location.dart';

class WeatherApiException implements Exception {
  final String message;
  WeatherApiException(this.message);
  @override
  String toString() => message;
}

class WeatherApiService {
  static const String _apiKey = 'api_key';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  /// Clima actual de una ciudad, por nombre (ej. "Bogota", "Madrid").
  Future<WeatherLocation> fetchCurrentWeatherByCity(String city) async {
    final uri = Uri.parse(
      '$_baseUrl/weather?q=${Uri.encodeComponent(city)}&appid=$_apiKey&units=metric&lang=es',
    );

    late final http.Response response;
    try {
      response = await http.get(uri).timeout(const Duration(seconds: 10));
    } catch (_) {
      throw WeatherApiException(
          'Sin conexión. Verifica tu internet e intenta de nuevo.');
    }

    if (response.statusCode == 404) {
      throw WeatherApiException('No se encontró la ciudad "$city".');
    }
    if (response.statusCode == 401) {
      throw WeatherApiException('API key inválida o no configurada.');
    }
    if (response.statusCode != 200) {
      throw WeatherApiException('Error del servidor (${response.statusCode}).');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return WeatherLocation.fromApiJson(json);
  }

  Future<List<ForecastPoint>> fetchForecast({
    required double lat,
    required double lon,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/forecast?lat=$lat&lon=$lon&appid=$_apiKey&units=metric&lang=es',
    );

    late final http.Response response;
    try {
      response = await http.get(uri).timeout(const Duration(seconds: 10));
    } catch (_) {
      throw WeatherApiException(
          'Sin conexión. Verifica tu internet e intenta de nuevo.');
    }

    if (response.statusCode != 200) {
      throw WeatherApiException(
          'No se pudo obtener el pronóstico (${response.statusCode}).');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final list = json['list'] as List;
    return list
        .map((e) => ForecastPoint.fromApiJson(e as Map<String, dynamic>))
        .toList();
  }

  /// URL del icono oficial de OpenWeatherMap para un icon_code dado.
  static String iconUrl(String iconCode) =>
      'https://openweathermap.org/img/wn/$iconCode@2x.png';
}
