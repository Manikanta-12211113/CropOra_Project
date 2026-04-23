import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:dio/dio.dart';

class LocationState {
  final String locationName;
  final double? latitude;
  final double? longitude;
  final bool isLoading;
  final String? error;

  LocationState({
    required this.locationName,
    this.latitude,
    this.longitude,
    this.isLoading = false,
    this.error,
  });

  LocationState copyWith({
    String? locationName,
    double? latitude,
    double? longitude,
    bool? isLoading,
    String? error,
  }) {
    return LocationState(
      locationName: locationName ?? this.locationName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class LocationNotifier extends StateNotifier<LocationState> {
  LocationNotifier() : super(LocationState(locationName: "Loading Location...")) {
    fetchLocation();
  }

  Future<void> fetchLocation() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        state = state.copyWith(isLoading: false, locationName: "Location Disabled");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          state = state.copyWith(isLoading: false, locationName: "Permission Denied");
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        state = state.copyWith(isLoading: false, locationName: "Permission Denied Forever");
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          Placemark place = placemarks[0];
          String name = "${place.locality ?? place.subAdministrativeArea ?? 'Unknown City'}, ${place.administrativeArea ?? ''}";
          // Clean up formatting
          name = name.trim().replaceAll(RegExp(r',\s*$'), '');
          
          state = state.copyWith(isLoading: false, locationName: name, latitude: position.latitude, longitude: position.longitude);
        } else {
          state = state.copyWith(isLoading: false, locationName: "Unknown Location", latitude: position.latitude, longitude: position.longitude);
        }
      } catch (e) {
        // Fallback for Flutter Web where native geocoding often fails without API keys
        try {
          final response = await Dio().get(
            'https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=${position.latitude}&longitude=${position.longitude}&localityLanguage=en'
          );
          String name = response.data['city'] ?? response.data['locality'] ?? "Unknown City";
          if (response.data['principalSubdivision'] != null) {
            name += ", ${response.data['principalSubdivision']}";
          }
          state = state.copyWith(isLoading: false, locationName: name, latitude: position.latitude, longitude: position.longitude);
        } catch (innerE) {
          state = state.copyWith(isLoading: false, locationName: "Coordinates: ${position.latitude.toStringAsFixed(2)}, ${position.longitude.toStringAsFixed(2)}", latitude: position.latitude, longitude: position.longitude);
        }
      }

    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString(), locationName: "Location Error");
    }
  }
}

final locationProvider = StateNotifierProvider<LocationNotifier, LocationState>((ref) {
  return LocationNotifier();
});
