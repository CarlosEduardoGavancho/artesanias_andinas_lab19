// ============================================================================
//  features/auth/domain/entities/firebase_user_entity.dart  (Lab 15)
//
//  Entidad de dominio para el usuario autenticado con Firebase.
//  Inmutable, sin imports de Firebase — solo Equatable.
// ============================================================================

import 'package:equatable/equatable.dart';

class FirebaseUserEntity extends Equatable {
  final String uid;
  final String email;
  final String displayName;
  final String photoUrl;
  final bool emailVerified;
  final String idToken;
  final String provider;

  const FirebaseUserEntity({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.photoUrl,
    required this.emailVerified,
    required this.idToken,
    required this.provider,
  });

  // Autenticado solo si hay uid y token válidos
  bool get isAuthenticated => uid.isNotEmpty && idToken.isNotEmpty;

  // Primer nombre del displayName ("Juan Pablo" → "Juan")
  String get firstName {
    final parts = displayName.trim().split(' ');
    return parts.isNotEmpty ? parts.first : '';
  }

  FirebaseUserEntity copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    bool? emailVerified,
    String? idToken,
    String? provider,
  }) =>
      FirebaseUserEntity(
        uid: uid ?? this.uid,
        email: email ?? this.email,
        displayName: displayName ?? this.displayName,
        photoUrl: photoUrl ?? this.photoUrl,
        emailVerified: emailVerified ?? this.emailVerified,
        idToken: idToken ?? this.idToken,
        provider: provider ?? this.provider,
      );

  @override
  List<Object?> get props =>
      [uid, email, displayName, photoUrl, emailVerified, idToken, provider];
}
