import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

class WeatherState {
  final double currentTemp;
  final String condition;
  final bool isLoading;
  final String? error;

  WeatherState({
    required this.currentTemp,
    required this.condition,
    this.isLoading = false,
    this.error,
  });

  WeatherState copyWith({
    double? currentTemp,
    String? condition,
    bool? isLoading,
    String? error,
  }) {
    return WeatherState(
      currentTemp: currentTemp ?? this.currentTemp,
      condition: condition ?? this.condition,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class WeatherNotifier extends StateNotifier<WeatherState> {
  WeatherNotifier() : super(WeatherState(currentTemp: 0.0, condition: "Loading..."));

  Future<void> fetchWeather(double lat, double lon) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await Dio().get(
        'https://api.open-meteo.com/v1/forecast',
        queryParameters: {
          'latitude': lat,
          'longitude': lon,
          'current_weather': true,
        },
      );

      final data = response.data['current_weather'];
      final double temp = data['temperature'];
      final int weatherCode = data['weathercode'];

      String condition = _getConditionFromCode(weatherCode);

      state = state.copyWith(
        isLoading: false,
        currentTemp: temp,
        condition: condition,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString(), condition: "Error");
    }
  }

  String _getConditionFromCode(int code) {
    if (code == 0) return 'Sunny and clear';
    if (code >= 1 && code <= 3) return 'Partly cloudy';
    if (code >= 45 && code <= 48) return 'Foggy';
    if (code >= 51 && code <= 67) return 'Rainy';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 95 && code <= 99) return 'Thunderstorm';
    return 'Clear forecast';
  }
}

final weatherProvider = StateNotifierProvider<WeatherNotifier, WeatherState>((ref) {
  return WeatherNotifier();
});
