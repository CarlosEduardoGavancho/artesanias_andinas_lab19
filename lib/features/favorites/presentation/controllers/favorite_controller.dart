// ============================================================================
//  features/favorites/presentation/controllers/favorite_controller.dart
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/favorite_entity.dart';
import '../../domain/usecases/get_favorites_usecase.dart';
import '../../domain/usecases/add_favorite_usecase.dart';
import '../../../products/domain/entities/product_entity.dart';

// Tipado con AsyncNotifier base para permitir overrideWith en tests
final favoritesProvider =
    AsyncNotifierProvider<AsyncNotifier<List<FavoriteEntity>>, List<FavoriteEntity>>(
  FavoritesController.new,
);

class FavoritesController extends AsyncNotifier<List<FavoriteEntity>> {
  late final GetFavoritesUseCase _getFavorites;
  late final AddFavoriteUseCase _addFavorite;
  late final RemoveFavoriteUseCase _removeFavorite;

  @override
  Future<List<FavoriteEntity>> build() async {
    _getFavorites = sl<GetFavoritesUseCase>();
    _addFavorite = sl<AddFavoriteUseCase>();
    _removeFavorite = sl<RemoveFavoriteUseCase>();
    return _load();
  }

  Future<List<FavoriteEntity>> _load() async {
    final result = await _getFavorites(NoParams());
    return result.fold(
      (f) => throw Exception(f.message),
      (list) => list,
    );
  }

  Future<void> addFavorite(ProductEntity product) async {
    await _addFavorite(
        AddFavoriteParams(productId: product.id, productName: product.name));
    state = AsyncValue.data(await _load());
  }

  Future<void> removeFavorite(int productId) async {
    final previousState = state;
    state = AsyncValue.data(
      (state.valueOrNull ?? [])
          .where((f) => f.productId != productId)
          .toList(),
    );
    final result =
        await _removeFavorite(RemoveFavoriteParams(productId: productId));
    result.fold(
      (_) => state = previousState,
      (_) async => state = AsyncValue.data(await _load()),
    );
  }
}

// ── Providers derivados ────────────────────────────────────────────────────

/// Retorna true si el producto con [productId] está en favoritos.
/// Usa ref.select() para evitar rebuilds innecesarios.
final isFavoriteProvider = Provider.family<bool, int>((ref, productId) {
  return ref
          .watch(favoritesProvider)
          .valueOrNull
          ?.any((f) => f.productId == productId) ??
      false;
});

/// Número total de favoritos — badge en AppBar.
final favoritesCountProvider = Provider<int>((ref) {
  return ref.watch(favoritesProvider).valueOrNull?.length ?? 0;
});
