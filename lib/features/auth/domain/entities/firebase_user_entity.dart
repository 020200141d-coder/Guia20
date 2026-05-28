// lib/features/auth/domain/entities/firebase_user_entity.dart
import 'package:equatable/equatable.dart';

enum SocialAuthProvider { google, apple, email }

class FirebaseUserEntity extends Equatable {
  final String uid;
  final String email;
  final String displayName;
  final String photoUrl;
  final String idToken;
  final SocialAuthProvider provider;
  final String role;

  const FirebaseUserEntity({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.photoUrl,
    required this.idToken,
    required this.provider,
    this.role = 'customer',
  });

  bool get isAuthenticated => uid.isNotEmpty && idToken.isNotEmpty;

  String get firstName => displayName.split(' ').first;

  FirebaseUserEntity copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    String? idToken,
    SocialAuthProvider? provider,
    String? role,
  }) {
    return FirebaseUserEntity(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      idToken: idToken ?? this.idToken,
      provider: provider ?? this.provider,
      role: role ?? this.role,
    );
  }

  @override
  List<Object?> get props =>
      [uid, email, displayName, photoUrl, idToken, provider, role];
}
