// ============================================================================
//  core/router/app_router.dart  (Lab 15 — guard reactivo Firebase)
//
//  GoRouter con refreshListenable basado en authStateProvider (Firebase stream).
//  _AuthChangeNotifier convierte el Stream de Firebase en Listenable.
//  La redirección se ejecuta cada vez que cambia el estado de autenticación.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/firebase_providers.dart';
import '../../features/products/presentation/pages/product_list_page.dart';
import '../../features/products/presentation/pages/product_detail_page.dart';
import '../../features/favorites/presentation/pages/favorites_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/orders/presentation/pages/orders_page.dart';
import '../../features/location/presentation/pages/location_page.dart';
import '../../features/camera/presentation/pages/camera_page.dart';
import '../../features/ai_chat/presentation/pages/chat_page.dart';

// Provider del router — necesita ref para escuchar authStateProvider
final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = _AuthChangeNotifier(ref);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: notifier,

    redirect: (BuildContext context, GoRouterState state) {
      final isAuth = ref.read(isAuthenticatedProvider);
      final isLoading = ref.read(authStateProvider).isLoading;
      final location = state.matchedLocation;
      final isLogin = location == '/login';
      // /products es público (modo invitado permitido)
      final isPublic = location.startsWith('/products');

      // Firebase aún está verificando la sesión guardada — esperar
      if (isLoading) return null;

      // Sin sesión en ruta protegida → login
      if (!isAuth && !isLogin && !isPublic) return '/login';

      // Con sesión en login → catálogo
      if (isAuth && isLogin) return '/products';

      return null;
    },

    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/products',
        name: 'products',
        builder: (context, state) => const ProductListPage(),
        routes: [
          GoRoute(
            path: ':id',
            name: 'product-detail',
            builder: (context, state) {
              final id = int.parse(state.pathParameters['id'] ?? '0');
              return ProductDetailPage(productId: id);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/favorites',
        name: 'favorites',
        builder: (context, state) => const FavoritesPage(),
      ),
      GoRoute(
        path: '/orders',
        name: 'orders',
        builder: (context, state) => const OrdersPage(),
      ),
      GoRoute(
        path: '/location',
        name: 'location',
        builder: (context, state) => const LocationPage(),
      ),
      GoRoute(
        path: '/camera',
        name: 'camera',
        builder: (context, state) {
          // extras opcionales: {'productId': '42', 'source': 'camera'|'gallery'}
          final extra = state.extra as Map<String, String?>?;
          return CameraPage(
            productId: extra?['productId'],
            initialSource: extra?['source'],
          );
        },
      ),
      GoRoute(
        path: '/chat',
        name: 'chat',
        builder: (context, state) {
          // extra: Map con contexto opcional del producto
          final extra = state.extra as Map<String, String?>?;
          return ChatPage(
            productContext: extra?['productContext'],
            productName: extra?['productName'],
          );
        },
      ),
    ],

    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Página no encontrada')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Ruta no encontrada: ${state.uri}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/products'),
              child: const Text('Ir al inicio'),
            ),
          ],
        ),
      ),
    ),
  );
});

// ── ChangeNotifier que convierte el Stream de Firebase en Listenable ─────────
class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier(Ref ref) {
    ref.listen(authStateProvider, (_, __) => notifyListeners());
  }
}
