import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/auth_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthModel> login(String email, String password);
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio client;

  AuthRemoteDataSourceImpl({required this.client});

  @override
  Future<AuthModel> login(String email, String password) async {
    try {
      // 🔥 NORMALIZAR EMAIL
      final normalizedEmail = email.trim().toLowerCase();

      // 🔥 MAPEAR GMAIL → FAKESTORE USER
      final username = _mapEmailToUser(normalizedEmail);

      // ⚠️ IMPORTANTE: password debe existir en FakeStore
      final safePassword = _mapPassword(password);

      final response = await client.post(
        '/auth/login',
        data: {
          'username': username,
          'password': safePassword,
        },
      );

      final data = response.data;

      if (data == null || data['token'] == null) {
        throw ServerException(message: 'Login fallido o token vacío');
      }

      return AuthModel(
        id: '1',
        name: username,
        email: normalizedEmail,
        role: 'customer',
        token: data['token'],
      );
    } catch (e) {
      throw ServerException(message: 'Error login: $e');
    }
  }

  @override
  Future<void> logout() async {}

  // =====================================================
  // 🔥 MAPEO DE EMAIL (GMAIL → USUARIO FAKESTORE)
  // =====================================================
  String _mapEmailToUser(String email) {
    switch (email) {
      case 'johnd@gmail.com':
        return 'johnd';

      case 'mor@gmail.com':
        return 'mor_2314';

      default:
        return email.split('@').first;
    }
  }

  // =====================================================
  // 🔥 MAPEO DE PASSWORD (FAKESTORE SOLO ACEPTA ESTOS)
  // =====================================================
  String _mapPassword(String password) {
    // usuario principal de prueba
    if (password == 'johnd@21_3') {
      return 'm38rmF\$';
    }

    return password;
  }
}