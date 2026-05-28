// lib/features/auth/data/repositories/firebase_auth_repository_impl.dart
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/firebase_user_entity.dart';
import '../../domain/repositories/firebase_auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';

class FirebaseAuthRepositoryImpl implements FirebaseAuthRepository {
  final FirebaseAuthDataSource dataSource;

  const FirebaseAuthRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, FirebaseUserEntity>> signInWithGoogle() async {
    try {
      final user = await dataSource.signInWithGoogle();
      return Right(user);
    } catch (e) {
      return Left(AuthFailure(message: 'Google Sign-In falló: $e'));
    }
  }

  @override
  Future<Either<Failure, FirebaseUserEntity>> signInWithApple() async {
    try {
      final user = await dataSource.signInWithApple();
      return Right(user);
    } catch (e) {
      return Left(AuthFailure(message: 'Apple Sign-In falló: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await dataSource.signOut();
      return const Right(null);
    } catch (e) {
      return Left(AuthFailure(message: 'Sign-Out falló: $e'));
    }
  }
}
