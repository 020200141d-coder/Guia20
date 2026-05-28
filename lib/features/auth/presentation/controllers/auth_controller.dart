// lib/features/auth/presentation/controllers/auth_controller.dart
// Lab 15 — Firebase Auth con Google/Apple Sign-In
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/providers/firebase_providers.dart';
import '../../domain/entities/firebase_user_entity.dart';
import '../../domain/usecases/firebase_auth_usecases.dart';

// Estado: null = no autenticado, FirebaseUserEntity = autenticado
final firebaseAuthControllerProvider =
    AsyncNotifierProvider<FirebaseAuthController, FirebaseUserEntity?>(
        FirebaseAuthController.new);

class FirebaseAuthController
    extends AsyncNotifier<FirebaseUserEntity?> {
  late final SignInWithGoogleUseCase _signInWithGoogle;
  late final SignInWithAppleUseCase _signInWithApple;
  late final FirebaseSignOutUseCase _signOut;

  @override
  Future<FirebaseUserEntity?> build() async {
    _signInWithGoogle = sl<SignInWithGoogleUseCase>();
    _signInWithApple = sl<SignInWithAppleUseCase>();
    _signOut = sl<FirebaseSignOutUseCase>();

    // Escuchar authStateChanges — sesión persiste automáticamente
    final firebaseUser = ref.watch(authStateProvider).valueOrNull;
    if (firebaseUser == null) return null;

    final idToken = await firebaseUser.getIdToken() ?? '';
    return FirebaseUserEntity(
      uid: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      displayName: firebaseUser.displayName ?? '',
      photoUrl: firebaseUser.photoURL ?? '',
      idToken: idToken,
      provider: SocialAuthProvider.google,
    );
  }

  Future<String?> signInWithGoogle() async {
    state = const AsyncValue.loading();
    final result = await _signInWithGoogle(NoParams());
    return result.fold(
      (failure) {
        state = const AsyncValue.data(null);
        return failure.message;
      },
      (user) {
        state = AsyncValue.data(user);
        return null;
      },
    );
  }

  Future<String?> signInWithApple() async {
    state = const AsyncValue.loading();
    final result = await _signInWithApple(NoParams());
    return result.fold(
      (failure) {
        state = const AsyncValue.data(null);
        return failure.message;
      },
      (user) {
        state = AsyncValue.data(user);
        return null;
      },
    );
  }

  Future<void> signOut() async {
    await _signOut(NoParams());
    state = const AsyncValue.data(null);
    // Limpiar también la sesión biométrica local
    ref.read(biometricSessionProvider.notifier).state = false;
  }
}
