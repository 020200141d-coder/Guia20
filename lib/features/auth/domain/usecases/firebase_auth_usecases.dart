// lib/features/auth/domain/usecases/firebase_auth_usecases.dart
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/firebase_user_entity.dart';
import '../repositories/firebase_auth_repository.dart';

class SignInWithGoogleUseCase
    implements UseCase<FirebaseUserEntity, NoParams> {
  final FirebaseAuthRepository repository;
  const SignInWithGoogleUseCase({required this.repository});

  @override
  Future<Either<Failure, FirebaseUserEntity>> call(NoParams params) =>
      repository.signInWithGoogle();
}

class SignInWithAppleUseCase
    implements UseCase<FirebaseUserEntity, NoParams> {
  final FirebaseAuthRepository repository;
  const SignInWithAppleUseCase({required this.repository});

  @override
  Future<Either<Failure, FirebaseUserEntity>> call(NoParams params) =>
      repository.signInWithApple();
}

class FirebaseSignOutUseCase implements UseCase<void, NoParams> {
  final FirebaseAuthRepository repository;
  const FirebaseSignOutUseCase({required this.repository});

  @override
  Future<Either<Failure, void>> call(NoParams params) =>
      repository.signOut();
}
