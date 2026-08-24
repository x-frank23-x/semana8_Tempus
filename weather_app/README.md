# Clima — App de información meteorológica (Flutter)

App móvil minimalista para consultar el clima actual y el pronóstico de
varias ubicaciones. Su diseño (colores de fondo, saludo e icono) cambia
según el momento del día: **mañana, día, atardecer o noche**.

## Funcionalidades

- Clima en tiempo real por ciudad, vía la API de **OpenWeatherMap**.
- Pronóstico extendido (bloques de 3 horas / 5 días) al abrir una ubicación.
- Persistencia local con **SQLite** (paquete `sqflite`): agregar y eliminar
  ubicaciones, que quedan disponibles sin conexión con su última lectura.
- Lista de ubicaciones guardadas con temperatura, descripción e icono.
- Interfaz de una sola mano: lista principal → detalle, con FAB para agregar
  y "swipe" para eliminar.
- Tema visual dinámico según la hora (`lib/core/time_theme.dart`), recalculado
  cada minuto.

## Arquitectura del proyecto

```
lib/
  core/time_theme.dart          -> clasifica la hora y define colores/iconos
  models/weather_location.dart  -> modelos WeatherLocation y ForecastPoint
  data/database_helper.dart     -> CRUD sobre SQLite (tabla `locations`)
  data/weather_api_service.dart -> llamadas HTTP a OpenWeatherMap
  screens/home_screen.dart          -> lista de ubicaciones guardadas
  screens/add_location_screen.dart  -> buscar y guardar una ciudad nueva
  screens/location_detail_screen.dart -> clima actual + pronóstico
  widgets/location_card.dart    -> tarjeta reutilizable de la lista
  main.dart                     -> entry point / MaterialApp
```

## Cómo ejecutarla

1. Instala [Flutter](https://docs.flutter.dev/get-started/install) y ábrelo
   con Android Studio (o VS Code con las extensiones de Flutter/Dart).
2. Consigue una API key gratuita en <https://openweathermap.org/api>
   (endpoint "Current Weather Data" + "5 Day / 3 Hour Forecast").
3. Reemplaza `TU_API_KEY_AQUI` en `lib/data/weather_api_service.dart`:
   ```dart
   static const String _apiKey = 'TU_API_KEY_AQUI';
   ```
4. Instala las dependencias:
   ```bash
   flutter pub get
   ```
5. Conecta un emulador/dispositivo Android y ejecuta:
   ```bash
   flutter run
   ```

## Notas para el video / sustentación

- El **guion** y la **presentación** para el video de máximo 5 minutos van
  en un archivo `.pptx` aparte (mismo tema visual: día/mañana/atardecer/noche).
- Para la demo en vivo conviene mostrar: agregar una ciudad (integración API),
  cerrar y volver a abrir la app (persistencia SQLite), y ver cómo cambia el
  fondo si se adelanta la hora del emulador (o mostrando capturas en distintos
  momentos del día).
