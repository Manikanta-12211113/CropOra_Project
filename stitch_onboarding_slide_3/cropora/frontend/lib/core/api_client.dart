import 'package:dio/dio.dart';
import 'package:frontend/core/constants.dart';
import 'package:frontend/core/secure_storage.dart';

class ApiClient {
  late final Dio dio;

  ApiClient() {
    dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          print('--- DIO REQUEST: ${options.method} ${options.baseUrl}${options.path}');
          print('--- DIO DATA: ${options.data}');
          final token = await secureStorage.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          print('--- DIO ERROR: ${e.message}');
          print('--- DIO RESPONSE: ${e.response?.data}');
          // Handle global errors e.g. 401 Unauthorized -> logout user
          return handler.next(e);
        },
      ),
    );
  }
}

final apiClient = ApiClient().dio;
