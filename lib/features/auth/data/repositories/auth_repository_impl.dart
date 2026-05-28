// ============================================================================
//  features/auth/data/repositories/auth_repository_impl.dart
// ============================================================================

import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';

import '../../domain/entities/auth_entity.dart';
import '../../domain/repositories/auth_repository.dart';

import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_datasource.dart';
import '../datasources/biometric_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSourceImpl localDataSource;
  final BiometricDataSource biometricDataSource;

  const AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.biometricDataSource,
  });

  @override
  Future<Either<Failure, AuthEntity>> login(
    String email,
    String password,
  ) async {
    try {
      final model = await remoteDataSource.login(email, password);
      final entity = model.toEntity();
      await localDataSource.saveSession(entity);
      return Right(entity);
    } on ServerException catch (e) {
      return Left(AuthFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    await localDataSource.clearSession();
    return const Right(null);
  }

  @override
  Future<Either<Failure, AuthEntity?>> getCurrentUser() async {
    final user = await localDataSource.getSession();
    return Right(user);
  }

  // ─────────────────────────────────────────────────────────
  // ✅ VERIFICAR si el dispositivo soporta biometría (CORREGIDO)
  // ─────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, bool>> isBiometricAvailable() async {
    try {
      final available = await biometricDataSource.isBiometricAvailable();
      return Right(available);
    } catch (e) {
      return Left(BiometricFailure(message: e.toString()));
    }
  }

  // ─────────────────────────────────────────────────────────
  // ✅ Autenticación biométrica mediante huella o Face ID
  // ─────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, bool>> authenticateWithBiometrics({
    required String reason,
  }) async {
    try {
      final result = await biometricDataSource.authenticate(reason: reason);
      return Right(result);
    } catch (e) {
      return Left(BiometricFailure(message: e.toString()));
    }
  }
}