import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../core/secure_storage.dart';
import 'package:dio/dio.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

class User {
  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String role;
  
  User({required this.id, required this.name, this.email, this.phone, required this.role});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'] ?? 'Unknown User',
      email: json['email'],
      phone: json['phone'],
      role: json['role'] ?? 'farmer',
    );
  }
}

class AuthState {
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;
  final User? user;

  AuthState({
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
    this.user,
  });

  AuthState copyWith({
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
    User? user,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState()) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final token = await secureStorage.getToken();
    if (token != null) {
      state = state.copyWith(isAuthenticated: true);
      await fetchUserProfile();
    }
  }

  Future<void> fetchUserProfile() async {
    try {
      final response = await apiClient.get('/users/me');
      final user = User.fromJson(response.data);
      state = state.copyWith(user: user);
    } catch (e) {
      print('Failed to fetch user profile: $e');
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await apiClient.post(
        '/login',
        data: FormData.fromMap({
          'username': email,
          'password': password,
        }),
      );
      
      final token = response.data['access_token'];
      await secureStorage.saveToken(token);
      state = state.copyWith(isLoading: false, isAuthenticated: true);
      await fetchUserProfile();
      return true;
    } on DioException catch (e) {
      print('DioError in login: ${e.response?.data}');
      print('DioError in login type: ${e.type}');
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data['detail'] ?? 'Login failed. Please try again.',
      );
      return false;
    } catch (e) {
      print('General error in login: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> register(String name, String identifier, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    
    // Simple check: if it contains '@', treat as email, else phone
    final isEmail = identifier.contains('@');
    final Map<String, dynamic> data = {
      'name': name,
      'password': password,
    };
    
    if (isEmail) {
      data['email'] = identifier;
    } else {
      data['phone'] = identifier;
    }

    try {
      await apiClient.post(
        '/register',
        data: data,
      );
      state = state.copyWith(isLoading: false);
      return true;
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data['detail'] ?? 'Registration failed. Please try again.',
      );
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> sendOtp(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await apiClient.post(
        '/send-otp',
        data: {'email': email},
      );
      state = state.copyWith(isLoading: false);
      return true;
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data['detail'] ?? 'Failed to send OTP. Please try again.',
      );
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> verifyOtp(String email, String otp) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await apiClient.post(
        '/verify-otp',
        data: {'email': email, 'otp': otp},
      );
      state = state.copyWith(isLoading: false);
      return true;
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data['detail'] ?? 'Failed to verify OTP. Please try again.',
      );
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> loginWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await apiClient.post('/login/google');
      
      final token = response.data['access_token'];
      await secureStorage.saveToken(token);
      state = state.copyWith(isLoading: false, isAuthenticated: true);
      await fetchUserProfile();
      return true;
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data['detail'] ?? 'Google Login failed. Please try again.',
      );
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    await secureStorage.deleteToken();
    state = AuthState(); // Reset state completely
  }
}
