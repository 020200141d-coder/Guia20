import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/entities/auth_entity.dart';
import '../../../../core/utils/user_role_mapper.dart';

class AuthLocalDataSourceImpl {
  final AppDatabase database;

  AuthLocalDataSourceImpl({required this.database});

  // ===============================
  // 🔥 SAVE SESSION (FIX DEFINITIVO)
  // ===============================
  Future<void> saveSession(AuthEntity u) async {
    try {
      // ✅ BORRAR SESIÓN ANTERIOR (EVITA DUPLICADO)
      await database.delete(database.cachedUsers).go();

      // ✅ INSERTAR NUEVA SESIÓN
      await database.into(database.cachedUsers).insertOnConflictUpdate(
        CachedUsersCompanion(
          id: Value(u.id),
          name: Value(u.name),
          email: Value(u.email),
          role: Value(u.role.name),
          tokenRef: Value(u.token),
          cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
        ),
      );

      print("✅ SESSION GUARDADA");
    } catch (e) {
      print("💥 ERROR GUARDANDO SESSION: $e");
    }
  }

  // ===============================
  // 🔥 GET SESSION
  // ===============================
  Future<AuthEntity?> getSession() async {
    try {
      final row =
          await database.select(database.cachedUsers).getSingleOrNull();

      if (row == null || row.tokenRef == null) return null;

      return AuthEntity(
        id: row.id,
        name: row.name,
        email: row.email,
        role: UserRoleMapper.fromString(row.role),
        token: row.tokenRef!,
      );
    } catch (e) {
      print("💥 ERROR OBTENIENDO SESSION: $e");
      return null;
    }
  }

  // ===============================
  // 🔥 CLEAR SESSION
  // ===============================
  Future<void> clearSession() async {
    await database.delete(database.cachedUsers).go();
    print("🗑️ SESSION ELIMINADA");
  }
}