import '../../features/auth/domain/entities/auth_entity.dart';

extension UserRoleMapper on UserRole {
  String toJson() => name;

  static UserRole fromString(String role) {
    switch (role) {
      case 'admin':
        return UserRole.admin;
      case 'artisan':
        return UserRole.artisan;
      default:
        return UserRole.customer;
    }
  }
}