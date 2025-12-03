import 'package:dio/dio.dart';
import 'package:finance_copilot/data/local/storage_service.dart';

class DioClient {
  static Dio createDio() {
    final dio = Dio(
      BaseOptions(
        // For Android emulator: use 'http://10.0.2.2:8000'
        // For iOS simulator: use 'http://localhost:8000'
        // For physical device: use 'http://YOUR_COMPUTER_IP:8000'
        baseUrl: 'http://localhost:8000', // Change to your backend URL
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );

    // Add interceptor for authentication
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await StorageService.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401) {
            // Handle unauthorized - clear token and redirect to login
            StorageService.clearToken();
          }
          return handler.next(error);
        },
      ),
    );

    return dio;
  }
}

