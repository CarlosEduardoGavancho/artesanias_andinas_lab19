// ============================================================================
//  lib/firebase_options.dart — PLACEHOLDER
//
//  Este archivo es generado automáticamente por FlutterFire CLI.
//  Ejecuta el siguiente comando para generar el real:
//
//    dart pub global activate flutterfire_cli
//    flutterfire configure
//
//  → Selecciona "artesanias-andinas-uac" en la lista
//  → Esto sobrescribirá este archivo con tus claves reales
//  → También generará android/app/google-services.json
//
//  ⚠ NO uses este archivo placeholder en producción.
// ============================================================================

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions: Linux no es soportado. '
          'Ejecuta: flutterfire configure',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions: Plataforma desconocida. '
          'Ejecuta: flutterfire configure',
        );
    }
  }

  // ── REEMPLAZA ESTOS VALORES CON LOS DE TU PROYECTO FIREBASE ──────────────
  // Ejecuta: flutterfire configure

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAwoIS5FLLj298ZLH6uD344NOfPF_RZHx4',
    appId: '1:530546983783:web:9581d661a1d347a61d65c2',
    messagingSenderId: '530546983783',
    projectId: 'artesanias-andinas-uac',
    authDomain: 'artesanias-andinas-uac.firebaseapp.com',
    storageBucket: 'artesanias-andinas-uac.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAOtjM14MrVhp2KgrXqyQHey1-Sl3fG2wo',
    appId: '1:530546983783:android:fead73479cdc1f741d65c2',
    messagingSenderId: '530546983783',
    projectId: 'artesanias-andinas-uac',
    storageBucket: 'artesanias-andinas-uac.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD6pR98gWSuaYoQLSiZjH6Tt9iIh5rW7ls',
    appId: '1:530546983783:ios:2c470c21f5efddd61d65c2',
    messagingSenderId: '530546983783',
    projectId: 'artesanias-andinas-uac',
    storageBucket: 'artesanias-andinas-uac.firebasestorage.app',
    iosClientId: '530546983783-r2ghck63tsu57ls8tuh4av863k2orovv.apps.googleusercontent.com',
    iosBundleId: 'com.example.artesaniasAndinas',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyD6pR98gWSuaYoQLSiZjH6Tt9iIh5rW7ls',
    appId: '1:530546983783:ios:2c470c21f5efddd61d65c2',
    messagingSenderId: '530546983783',
    projectId: 'artesanias-andinas-uac',
    storageBucket: 'artesanias-andinas-uac.firebasestorage.app',
    iosClientId: '530546983783-r2ghck63tsu57ls8tuh4av863k2orovv.apps.googleusercontent.com',
    iosBundleId: 'com.example.artesaniasAndinas',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAwoIS5FLLj298ZLH6uD344NOfPF_RZHx4',
    appId: '1:530546983783:web:20ba3a139f008c001d65c2',
    messagingSenderId: '530546983783',
    projectId: 'artesanias-andinas-uac',
    authDomain: 'artesanias-andinas-uac.firebaseapp.com',
    storageBucket: 'artesanias-andinas-uac.firebasestorage.app',
  );

}