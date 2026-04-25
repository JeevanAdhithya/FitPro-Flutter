import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/env.dart';

class WeatherData {
  final String condition;
  final String description;
  final double temp;
  final int humidity;
  final String icon;
  final String cityName;

  const WeatherData({
    required this.condition,
    required this.description,
    required this.temp,
    required this.humidity,
    required this.icon,
    required this.cityName,
  });

  String get emoji {
    switch (condition.toLowerCase()) {
      case 'clear': return '☀️';
      case 'clouds': return '☁️';
      case 'rain':
      case 'drizzle': return '🌧️';
      case 'thunderstorm': return '⛈️';
      case 'snow': return '❄️';
      case 'mist':
      case 'fog':
      case 'haze': return '🌫️';
      default: return '🌤️';
    }
  }
}

class WeatherService extends ChangeNotifier {
  WeatherData? _weather;
  bool _isLoading = false;
  String? _error;

  WeatherData? get weather => _weather;
  bool get isLoading => _isLoading;
  String? get error => _error;

  WeatherService() {
    _loadCachedWeather();
    fetchWeather();
  }

  Future<void> _loadCachedWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('weather_cache');
    if (cached != null) {
      try {
        final map = jsonDecode(cached) as Map<String, dynamic>;
        _weather = WeatherData(
          condition: map['condition'],
          description: map['description'],
          temp: (map['temp'] as num).toDouble(),
          humidity: map['humidity'],
          icon: map['icon'],
          cityName: map['cityName'],
        );
        notifyListeners();
      } catch (_) {}
    }
  }

  Future<void> fetchWeather({bool forceRefresh = false}) async {
    if (_isLoading) return;
    
    // Optimistic caching: only fetch if data is missing or forced
    if (!forceRefresh && _weather != null) {
      debugPrint('Weather already loaded. Skipping fetch.');
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Default to Chennai if location fails
      double lat = 13.0827;
      double lon = 80.2707;

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _error = 'Location services disabled';
      } else {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }

        if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
          final pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
            ),
          ).timeout(const Duration(seconds: 10));
          lat = pos.latitude;
          lon = pos.longitude;
        }
      }

      final uri = Uri.parse('${Env.weatherBaseUrl}?lat=$lat&lon=$lon&appid=${Env.weatherApiKey}&units=metric');
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _weather = WeatherData(
          condition: data['weather'][0]['main'],
          description: data['weather'][0]['description'],
          temp: (data['main']['temp'] as num).toDouble(),
          humidity: data['main']['humidity'],
          icon: data['weather'][0]['icon'],
          cityName: data['name'],
        );

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('weather_cache', jsonEncode({
          'condition': _weather!.condition,
          'description': _weather!.description,
          'temp': _weather!.temp,
          'humidity': _weather!.humidity,
          'icon': _weather!.icon,
          'cityName': _weather!.cityName,
        }));
      } else {
        _error = 'Failed to load weather data';
      }
    } catch (e) {
      _error = 'Location access or network error';
      debugPrint('Weather fetch error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
