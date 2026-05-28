// lib/core/providers/firebase_providers.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 1. Singleton de FirebaseAuth
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

// 2. Stream reactivo — corazón del Lab 15
// Emite User? al iniciar sesión, null al cerrar
// Firebase persiste el token en Keychain/Keystore automáticamente
final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(firebaseAuthProvider).authStateChanges(),
);

// 3. Derivado: ¿hay sesión activa? (Firebase O biometría local)
final isAuthenticatedProvider = Provider<bool>(
  (ref) {
    final firebaseAuth = ref.watch(authStateProvider).valueOrNull != null;
    final biometricAuth = ref.watch(biometricSessionProvider);
    return firebaseAuth || biometricAuth;
  },
);

// 4. Sesión biométrica local — true cuando el usuario autenticó con huella
final biometricSessionProvider = StateProvider<bool>((ref) => false);
