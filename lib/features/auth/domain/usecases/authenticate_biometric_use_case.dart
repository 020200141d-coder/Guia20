import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/auth_repository.dart';

class AuthenticateBiometricParams {
  final String reason;
  const AuthenticateBiometricParams({required this.reason});
}

class AuthenticateBiometricUseCase {
  final AuthRepository repository;
  AuthenticateBiometricUseCase(this.repository);

  Future<Either<Failure, bool>> call(
    AuthenticateBiometricParams params,
  ) async {
    // Verificar disponibilidad de biometría
    final availableResult = await repository.isBiometricAvailable();
    
    return availableResult.fold(
      (failure) => Left(failure),
      (isAvailable) async {
        if (!isAvailable) {
          return const Left(BiometricFailure(
            message: "Biometría no disponible en este dispositivo",
          ));
        }
        return await repository.authenticateWithBiometrics(
          reason: params.reason,
        );
      },
    );
  }
}