import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_copilot/data/remote/api_client.dart';
import 'package:finance_copilot/data/remote/dio_client.dart';
import 'package:finance_copilot/data/local/storage_service.dart';
import 'package:finance_copilot/data/models/user_model.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final dio = DioClient.createDio();
  return ApiClient(dio);
});

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(apiClientProvider));
});

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;

  AuthState({
    this.user,
    this.isLoading = false,
    this.error,
  });

  bool get isAuthenticated => user != null;
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _apiClient;

  AuthNotifier(this._apiClient) : super(AuthState()) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final token = await StorageService.getToken();
    if (token != null) {
      try {
        final user = await _apiClient.getCurrentUser();
        state = AuthState(user: user);
      } catch (e) {
        // Silently fail if backend is not available
        await StorageService.clearToken();
      }
    }
  }

  Future<bool> signup(String email, String name, String password) async {
    state = AuthState(isLoading: true);
    try {
      final user = await _apiClient.signup({
        'email': email,
        'name': name,
        'password': password,
      });
      state = AuthState(user: user);
      return true;
    } catch (e) {
      state = AuthState(error: e.toString());
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    state = AuthState(isLoading: true, error: null);
    try {
      final response = await _apiClient.login(email, password);
      final token = response['access_token'] as String;
      await StorageService.saveToken(token);
      
      final user = await _apiClient.getCurrentUser();
      await StorageService.saveUserId(user.id);
      
      state = AuthState(user: user);
      return true;
    } catch (e) {
      state = AuthState(error: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    await StorageService.clearToken();
    state = AuthState();
  }
}

