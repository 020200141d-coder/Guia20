import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/usecases/authenticate_biometric_usecase.dart';
import '../../../../core/di/injection_container.dart';

final biometricControllerProvider =
    StateNotifierProvider<BiometricController, AsyncValue<bool>>(
  (ref) => BiometricController(sl()),
);

class BiometricController extends StateNotifier<AsyncValue<bool>> {
  final AuthenticateBiometricUseCase useCase;

  BiometricController(this.useCase)
      : super(const AsyncData(false));

  Future<void> authenticate() async {
    state = const AsyncLoading();

    final result = await useCase(
      const AuthenticateBiometricParams(
        reason: 'Autenticarse con biometría',
      ),
    );

    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (success) => AsyncData(success),
    );
  }
}