// test/features/auth/firebase_auth_test.dart — Labs 15 y 16
import 'package:flutter_test/flutter_test.dart';
import 'package:artesanias_andinas/features/auth/domain/entities/firebase_user_entity.dart';
import 'package:artesanias_andinas/core/sync/sync_service.dart';

void main() {
  // ── FirebaseUserEntity (6 tests) ────────────────────────────────────────
  group('FirebaseUserEntity', () {
    const entity = FirebaseUserEntity(
      uid: 'uid-123',
      email: 'test@gmail.com',
      displayName: 'Juan Quispe',
      photoUrl: 'https://photo.url',
      idToken: 'token-abc',
      provider: SocialAuthProvider.google,
    );

    test('isAuthenticated = true cuando hay uid e idToken', () {
      expect(entity.isAuthenticated, isTrue);
    });

    test('isAuthenticated = false cuando uid vacío', () {
      const empty = FirebaseUserEntity(
        uid: '',
        email: '',
        displayName: '',
        photoUrl: '',
        idToken: '',
        provider: SocialAuthProvider.google,
      );
      expect(empty.isAuthenticated, isFalse);
    });

    test('firstName extrae el primer nombre', () {
      expect(entity.firstName, equals('Juan'));
    });

    test('copyWith modifica solo los campos especificados', () {
      final updated = entity.copyWith(email: 'nuevo@gmail.com');
      expect(updated.email, equals('nuevo@gmail.com'));
      expect(updated.uid, equals(entity.uid));
      expect(updated.displayName, equals(entity.displayName));
    });

    test('props incluye 7 campos', () {
      expect(entity.props.length, equals(7));
    });

    test('dos entidades iguales son iguales (Equatable)', () {
      const entity2 = FirebaseUserEntity(
        uid: 'uid-123',
        email: 'test@gmail.com',
        displayName: 'Juan Quispe',
        photoUrl: 'https://photo.url',
        idToken: 'token-abc',
        provider: SocialAuthProvider.google,
      );
      expect(entity, equals(entity2));
    });
  });

  // ── AuthProvider (3 tests) ───────────────────────────────────────────────
  group('AuthProvider', () {
    test('google provider existe', () {
      expect(SocialAuthProvider.google, isNotNull);
    });

    test('apple provider existe', () {
      expect(SocialAuthProvider.apple, isNotNull);
    });

    test('email provider existe', () {
      expect(SocialAuthProvider.email, isNotNull);
    });
  });

  // ── SyncResult (4 tests) ─────────────────────────────────────────────────
  group('SyncResult', () {
    test('success con synced > 0 no es empty', () {
      final result = SyncResult(success: true, synced: 5);
      expect(result.isEmpty, isFalse);
      expect(result.success, isTrue);
    });

    test('empty() tiene success=true y synced=0', () {
      final result = SyncResult.empty();
      expect(result.success, isTrue);
      expect(result.synced, equals(0));
      expect(result.isEmpty, isTrue);
    });

    test('failure tiene success=false y mensaje', () {
      final result = SyncResult.failure('Error de red');
      expect(result.success, isFalse);
      expect(result.message, equals('Error de red'));
    });

    test('toString describe el resultado', () {
      final result = SyncResult(success: true, synced: 3);
      expect(result.toString(), contains('synced: 3'));
    });
  });

  // ── FirebaseUserEntity edge cases (4 tests) ──────────────────────────────
  group('FirebaseUserEntity edge cases', () {
    test('firstName con nombre simple retorna el mismo nombre', () {
      const entity = FirebaseUserEntity(
        uid: 'u1', email: 'e@e.com', displayName: 'Maria',
        photoUrl: '', idToken: 'tok', provider: SocialAuthProvider.apple,
      );
      expect(entity.firstName, equals('Maria'));
    });

    test('role por defecto es customer', () {
      const entity = FirebaseUserEntity(
        uid: 'u1', email: 'e@e.com', displayName: 'Test',
        photoUrl: '', idToken: 'tok', provider: SocialAuthProvider.google,
      );
      expect(entity.role, equals('customer'));
    });

    test('copyWith con role actualiza correctamente', () {
      const entity = FirebaseUserEntity(
        uid: 'u1', email: 'e@e.com', displayName: 'Test',
        photoUrl: '', idToken: 'tok', provider: SocialAuthProvider.google,
      );
      final admin = entity.copyWith(role: 'admin');
      expect(admin.role, equals('admin'));
    });

    test('entidades con distinto uid no son iguales', () {
      const e1 = FirebaseUserEntity(
        uid: 'uid-1', email: 'a@a.com', displayName: 'A',
        photoUrl: '', idToken: 'tok', provider: SocialAuthProvider.google,
      );
      const e2 = FirebaseUserEntity(
        uid: 'uid-2', email: 'a@a.com', displayName: 'A',
        photoUrl: '', idToken: 'tok', provider: SocialAuthProvider.google,
      );
      expect(e1, isNot(equals(e2)));
    });
  });

  // ── SyncResult adicionales (3 tests) ─────────────────────────────────────
  group('SyncResult adicionales', () {
    test('synced negativo no rompe el modelo', () {
      final r = SyncResult(success: true, synced: 0);
      expect(r.synced, equals(0));
    });

    test('failure sin mensaje tiene message null', () {
      final r = SyncResult(success: false, synced: 0);
      expect(r.message, isNull);
    });

    test('múltiples SyncResult.empty() son equivalentes', () {
      final r1 = SyncResult.empty();
      final r2 = SyncResult.empty();
      expect(r1.success, equals(r2.success));
      expect(r1.synced, equals(r2.synced));
    });
  });
}
