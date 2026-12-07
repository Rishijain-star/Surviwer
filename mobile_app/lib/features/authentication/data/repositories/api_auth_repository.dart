import '../../../../app/config/app_config.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/authenticated_user.dart';

class ApiAuthRepository {
  ApiAuthRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<AuthenticatedUser> signIn({
    required String identifier,
    required String password,
  }) async {
    if (AppConfig.apiBaseUrl.isEmpty) {
      throw const AuthException(
        'The application server is not configured. Please contact support.',
      );
    }

    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/v1/auth/login',
        data: <String, Object?>{
          'identifier': identifier.trim(),
          'password': password,
          'device_name': 'vessel-draft-survey-mobile',
        },
      );
      final body = response.data;
      final token = body?['token'] as String?;
      final user = body?['user'];
      if (token == null || user is! Map<String, dynamic>) {
        throw const AuthException(
          'The server returned an invalid login response.',
        );
      }
      await _apiClient.saveAccessToken(token);
      await _apiClient.saveCachedUser(user);
      return AuthenticatedUser(
        id: user['id'].toString(),
        email: user['email'] as String? ?? '',
        displayName: user['name'] as String?,
      );
    } on AuthException {
      rethrow;
    } on ApiException catch (error) {
      throw AuthException(error.message, cause: error);
    } catch (error) {
      throw AuthException('Unable to sign in right now.', cause: error);
    }
  }

  Future<AuthenticatedUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/v1/auth/register',
        data: <String, Object?>{
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
          'device_name': 'vessel-draft-survey-mobile',
        },
      );
      final body = response.data;
      final token = body?['token'] as String?;
      final user = body?['user'];
      if (token == null || user is! Map<String, dynamic>) {
        throw const AuthException(
          'The server returned an invalid registration response.',
        );
      }
      await _apiClient.saveAccessToken(token);
      await _apiClient.saveCachedUser(user);
      return AuthenticatedUser(
        id: user['id'].toString(),
        email: user['email'] as String? ?? '',
        displayName: user['name'] as String?,
      );
    } on ApiException catch (error) {
      throw AuthException(error.message, cause: error);
    }
  }

  Future<void> signOut() async {
    await _apiClient.clearAccessToken();
    await _apiClient.clearCachedUser();
  }

  Future<String> requestOtp({
    required String identifier,
    String purpose = 'login',
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/api/v1/auth/request-otp',
      data: {'identifier': identifier.trim(), 'purpose': purpose},
    );
    final challengeId = response.data?['challenge_id'] as String?;
    if (challengeId == null || challengeId.isEmpty) {
      throw const AuthException(
        'The verification code could not be requested.',
      );
    }
    return challengeId;
  }

  Future<void> resetPassword({
    required String challengeId,
    required String code,
    required String newPassword,
  }) async {
    await _apiClient.post<dynamic>(
      '/api/v1/auth/reset-password',
      data: {
        'challenge_id': challengeId,
        'code': code.trim(),
        'new_password': newPassword,
      },
    );
  }

  Future<AuthenticatedUser> verifyOtp({
    required String challengeId,
    required String code,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/v1/auth/verify-otp',
        data: {
          'challenge_id': challengeId,
          'code': code.trim(),
          'device_name': 'vessel-draft-survey-mobile-otp',
        },
      );
      final body = response.data;
      final token = body?['token'] as String?;
      final user = body?['user'];
      if (token == null || user is! Map<String, dynamic>) {
        throw const AuthException(
          'The server returned an invalid OTP response.',
        );
      }
      await _apiClient.saveAccessToken(token);
      await _apiClient.saveCachedUser(user);
      return AuthenticatedUser(
        id: user['id'].toString(),
        email: user['email'] as String? ?? '',
        displayName: user['name'] as String?,
      );
    } on ApiException catch (error) {
      throw AuthException(error.message, cause: error);
    }
  }
}
