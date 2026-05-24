// ============================================================================
//  main.dart  (Lab 15 — Firebase)
//
//  Firebase se inicializa ANTES de runApp() y ANTES de di.init().
//  El router ahora es un provider (appRouterProvider) para que pueda
//  escuchar los cambios reactivos de authStateProvider.
// ============================================================================

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_options.dart';
import 'core/di/injection_container.dart' as di;
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ⭐ Firebase debe inicializarse ANTES de runApp()
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await di.init();

  runApp(
    const ProviderScope(
      child: ArtesaniasApp(),
    ),
  );
}

class ArtesaniasApp extends ConsumerWidget {
  const ArtesaniasApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Artesanías Andinas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
