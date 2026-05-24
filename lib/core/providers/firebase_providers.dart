// ============================================================================
//  core/providers/firebase_providers.dart  (Lab 15)
//
//  Centraliza los 3 providers esenciales de Firebase Auth en Riverpod.
//  authStateProvider es el corazón reactivo: todos los guards derivan de él.
// ============================================================================

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 1. Singleton de FirebaseAuth
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

// 2. ⭐ Stream reactivo — corazón del Lab 15
//    Emite User? al iniciar sesión, null al cerrar.
//    Firebase persiste el token en Keychain/Keystore automáticamente.
final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(firebaseAuthProvider).authStateChanges(),
);

// 3. Derivado: ¿hay sesión activa?
final isAuthenticatedProvider = Provider<bool>(
  (ref) => ref.watch(authStateProvider).valueOrNull != null,
);

// 4. Usuario actual como AsyncValue — para ref.read(currentUserProvider).valueOrNull
//    Usado en Lab 19 para cargar historial de chat con el uid del usuario.
final currentUserProvider = Provider<AsyncValue<User?>>(
  (ref) => ref.watch(authStateProvider),
);
