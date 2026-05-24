// ============================================================================
//  features/auth/data/datasources/firebase_auth_datasource.dart  (Lab 15)
//
//  Implementa Google Sign-In y Apple Sign-In con Firebase Auth.
//  Google: 4 pasos OAuth2.
//  Apple: nonce SHA-256 obligatorio contra replay attacks.
// ============================================================================

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../domain/entities/firebase_user_entity.dart';

abstract class FirebaseAuthDataSource {
  Future<FirebaseUserEntity> signInWithGoogle();
  Future<FirebaseUserEntity> signInWithApple();
  Future<void> signOut();
  Future<FirebaseUserEntity?> getCurrentUser();
}

class FirebaseAuthDataSourceImpl implements FirebaseAuthDataSource {
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  FirebaseAuthDataSourceImpl({
    required FirebaseAuth auth,
    required GoogleSignIn googleSignIn,
  })  : _auth = auth,
        _googleSignIn = googleSignIn;

  // ── Google Sign-In (4 pasos) ─────────────────────────────────────────────

  @override
  Future<FirebaseUserEntity> signInWithGoogle() async {
    // 1. Abre la UI nativa de selección de cuenta
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) throw Exception('Google Sign-In cancelado por el usuario');

    // 2. Obtiene tokens OAuth
    final googleAuth = await googleUser.authentication;

    // 3. Crea credencial para Firebase
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    // 4. Autentica en Firebase y obtiene JWT
    final userCredential = await _auth.signInWithCredential(credential);
    return _toEntity(userCredential.user!);
  }

  // ── Apple Sign-In (nonce SHA-256 obligatorio) ────────────────────────────

  @override
  Future<FirebaseUserEntity> signInWithApple() async {
    // 1. Genera un nonce aleatorio
    final rawNonce = _generateNonce();

    // 2. Lo hashea con SHA-256 (Apple verifica el hash)
    final hashedNonce = _sha256ofString(rawNonce);

    // 3. Abre la UI de Apple con el hash
    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );

    // 4. Crea credencial OAuth con el nonce original (sin hashear)
    final oauthCredential = OAuthProvider('apple.com').credential(
      idToken: appleCredential.identityToken,
      rawNonce: rawNonce,
    );

    // 5. Autentica en Firebase
    final userCredential = await _auth.signInWithCredential(oauthCredential);
    return _toEntity(userCredential.user!);
  }

  @override
  Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  @override
  Future<FirebaseUserEntity?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _toEntity(user);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Future<FirebaseUserEntity> _toEntity(User user) async {
    final idToken = await user.getIdToken() ?? '';
    final provider = user.providerData.isNotEmpty
        ? user.providerData.first.providerId
        : 'unknown';

    return FirebaseUserEntity(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
      photoUrl: user.photoURL ?? '',
      emailVerified: user.emailVerified,
      idToken: idToken,
      provider: provider,
    );
  }

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)])
        .join();
  }

  String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
