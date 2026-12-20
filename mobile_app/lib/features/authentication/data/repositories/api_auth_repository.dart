import '../../../../app/config/app_config.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/authenticated_user.dart';

class ApiAuthRepository {
  ApiAuthRepository(this._apiClient);

  final ApiClient _apiClient;
  DateTime? _lastOtpRequest;
  void _identifier(String value) {
    if (value.trim().length < 3 || value.length > 190)
      throw const AuthException(
        'Enter a valid email, username or mobile number.',
      );
  }

  void _password(String value) {
    if (value.length < 8 || value.trim().isEmpty)
      throw const AuthException('Password must contain at least 8 characters.');
  }

  void _otp(String value) {
    if (!RegExp(r'^\d{6}$').hasMatch(value.trim()))
      throw const AuthException('Enter the 6-digit verification code.');
  }

  Future<AuthenticatedUser> signIn({
    required String identifier,
    required String password,
  }) async {
    _identifier(identifier);
    if (password.isEmpty) throw const AuthException('Enter your password.');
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
      await _apiClient.saveCachedUser(user);
      await _apiClient.saveAccessToken(token);
      sessionRevision.value++;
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
    _identifier(email);
    _password(password);
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.trim()) ||
        name.trim().isEmpty)
      throw const AuthException('Enter your name and a valid email.');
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
      await _apiClient.saveCachedUser(user);
      await _apiClient.saveAccessToken(token);
      sessionRevision.value++;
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
    try {
      await _apiClient
          .post<dynamic>('/api/v1/auth/logout')
          .timeout(const Duration(seconds: 3));
    } catch (_) {
      // Local logout must remain available without a network connection.
    } finally {
      await _apiClient.clearAccessToken();
      await _apiClient.clearCachedUser();
    }
  }

  Future<String> requestOtp({
    required String identifier,
    String purpose = 'login',
  }) async {
    _identifier(identifier);
    if (_lastOtpRequest != null &&
        DateTime.now().difference(_lastOtpRequest!) <
            const Duration(seconds: 60))
      throw const AuthException(
        'Wait 60 seconds before requesting another code.',
      );
    _lastOtpRequest = DateTime.now();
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
    _otp(code);
    _password(newPassword);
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
    _otp(code);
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
      await _apiClient.saveCachedUser(user);
      await _apiClient.saveAccessToken(token);
      sessionRevision.value++;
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
