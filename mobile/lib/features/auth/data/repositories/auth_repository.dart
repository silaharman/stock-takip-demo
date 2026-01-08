/// Auth Repository
/// Handles authentication API calls
library;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/user.dart';

/// Auth repository provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(dioProvider));
});

/// Auth Repository
class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  /// Login with username and password
  Future<AuthResult> login(String username, String password) async {
    try {
      final response = await _dio.post(
        ApiConstants.login,
        data: {
          'username': username,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;

        // Store tokens
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', data['access']);
        await prefs.setString('refresh_token', data['refresh']);

        // Parse user
        final user = User.fromJson(data['user']);

        return AuthResult.success(user);
      }

      return const AuthResult.failure('Giriş başarısız');
    } on DioException catch (e) {
      final message = e.response?.data?['error'] ?? 'Bağlantı hatası';
      return AuthResult.failure(message);
    } catch (e) {
      return AuthResult.failure('Beklenmeyen bir hata oluştu');
    }
  }

  /// Register new user
  Future<AuthResult> register({
    required String username,
    required String email,
    required String password,
    String? firstName,
    String? lastName,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.register,
        data: {
          'username': username,
          'email': email,
          'password': password,
          'password_confirm': password,
          'first_name': firstName ?? '',
          'last_name': lastName ?? '',
        },
      );

      if (response.statusCode == 201) {
        final data = response.data;

        // Store tokens
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', data['access']);
        await prefs.setString('refresh_token', data['refresh']);

        // Parse user
        final user = User.fromJson(data['user']);

        return AuthResult.success(user);
      }

      return const AuthResult.failure('Kayıt başarısız');
    } on DioException catch (e) {
      final errors = e.response?.data;
      String message = 'Kayıt başarısız';
      if (errors is Map) {
        message = errors.values.first?.toString() ?? message;
      }
      return AuthResult.failure(message);
    } catch (e) {
      return AuthResult.failure('Beklenmeyen bir hata oluştu');
    }
  }

  /// Get current user profile
  Future<User?> getProfile() async {
    try {
      final response = await _dio.get(ApiConstants.profile);

      if (response.statusCode == 200) {
        return User.fromJson(response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Logout - clear stored tokens
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('access_token');
  }
}

/// Auth result wrapper
class AuthResult {
  final User? user;
  final String? error;
  final bool isSuccess;

  const AuthResult._({this.user, this.error, required this.isSuccess});

  const AuthResult.success(User user)
      : user = user,
        error = null,
        isSuccess = true;

  const AuthResult.failure(String message)
      : user = null,
        error = message,
        isSuccess = false;
}
