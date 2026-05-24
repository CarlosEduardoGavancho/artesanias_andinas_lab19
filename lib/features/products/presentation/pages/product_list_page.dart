// ============================================================================
//  features/products/presentation/pages/product_list_page.dart
//  LAB 13 v2 — ConsumerWidget con AsyncValue, filteredProductsProvider,
//  SearchBarWidget, ref.watch / ref.read / ref.listen correctos.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../features/auth/presentation/controllers/auth_controller.dart';
import '../../../../features/favorites/presentation/controllers/favorite_controller.dart';
import '../../domain/entities/product_entity.dart';
import '../controllers/product_controller.dart';
import '../widgets/product_card.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/premium_toggle.dart';

class ProductListPage extends ConsumerWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ── PATRÓN 1: ref.watch() — suscripción reactiva ──────────────────────
    final productsState = ref.watch(productListProvider);
    final filtered = ref.watch(filteredProductsProvider);
    final filteredCount = ref.watch(filteredCountProvider);  // Parte 6
    final favCount = ref.watch(favoritesCountProvider);
    final isAuth = ref.watch(isAuthenticatedProvider);

    // ── PATRÓN 2: ref.listen() — efecto secundario (SnackBar) ────────────
    ref.listen<AsyncValue<List<ProductEntity>>>(
      productListProvider,
      (previous, next) {
        if (next.hasError && !(previous?.hasError ?? false)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${next.error}')),
          );
        }
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Artesanías Andinas'),
            // Parte 6 — Tarea 3: conteo en tiempo real junto al filtro activo
            Text(
              '$filteredCount producto${filteredCount == 1 ? '' : 's'} encontrado${filteredCount == 1 ? '' : 's'}',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          // Botón Asistente IA — Lab 19
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            tooltip: 'Asistente IA',
            onPressed: () => context.push('/chat'),
          ),
          // Botón GPS — ver artesanos cercanos (Lab 17)
          IconButton(
            icon: const Icon(Icons.map),
            tooltip: 'Ver artesanos cercanos',
            onPressed: () => context.push('/location'),
          ),
          // Badge de favoritos
          Stack(
            alignment: Alignment.topRight,
            children: [
              IconButton(
                icon: const Icon(Icons.favorite_border),
                tooltip: 'Mis favoritos',
                onPressed: () => context.go('/favorites'),
              ),
              if (favCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 8,
                    backgroundColor: Colors.red,
                    child: Text(
                      '$favCount',
                      style: const TextStyle(fontSize: 10, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
          // Sesión
          if (isAuth)
            _LogoutButton(
              userName: ref.watch(authProvider).valueOrNull?.firstName ?? '',
            )
          else
            IconButton(
              icon: const Icon(Icons.login),
              tooltip: 'Iniciar sesión',
              onPressed: () => context.go('/login'),
            ),
        ],
      ),
      body: Column(
        children: [
          const SearchBarWidget(),
          const CategoryFilterBar(),
          // Parte 6 — Tarea 4: PremiumToggle
          const PremiumToggle(),
          Expanded(
            child: productsState.when(
              loading: () => const _SkeletonLoader(),
              error: (error, _) => _ErrorView(
                message: error.toString(),
                // ── PATRÓN 3: ref.read() en callback ──────────────────
                onRetry: () => ref.invalidate(productListProvider),
              ),
              data: (_) => filtered.isEmpty
                  ? const Center(child: Text('No se encontraron productos'))
                  : RefreshIndicator(
                      onRefresh: () async =>
                          ref.invalidate(productListProvider),
                      child: GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (ctx, i) => ProductCard(
                          product: filtered[i],
                          onTap: () =>
                              context.go('/products/${filtered[i].id}'),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Skeleton loader ───────────────────────────────────────────────────────────
class _SkeletonLoader extends StatelessWidget {
  const _SkeletonLoader();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

// ── Vista de error ────────────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }
}

// ── Widget de logout ──────────────────────────────────────────────────────────
class _LogoutButton extends ConsumerWidget {
  final String userName;
  const _LogoutButton({required this.userName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.account_circle_outlined),
      tooltip: userName,
      onSelected: (value) async {
        if (value == 'logout') {
          await ref.read(authProvider.notifier).signOut();
          if (context.mounted) context.go('/login');
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          enabled: false,
          child: Text(userName,
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout, size: 18),
              SizedBox(width: 8),
              Text('Cerrar sesión'),
            ],
          ),
        ),
      ],
    );
  }
}
