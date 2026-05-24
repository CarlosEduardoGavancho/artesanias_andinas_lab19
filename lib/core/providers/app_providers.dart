// =============================================================================
//  lib/core/providers/app_providers.dart  (Labs 13-16)
//
//  Re-exporta providers globales para acceso unificado en la UI.
//  isAuthenticatedProvider viene de firebase_providers.dart (Lab 15).
// =============================================================================

export '../../features/products/presentation/controllers/product_controller.dart'
    show
        productListProvider,
        selectedCategoryProvider,
        filteredProductsProvider,
        searchQueryProvider,
        searchResultsProvider;

export '../../features/favorites/presentation/controllers/favorite_controller.dart'
    show favoritesProvider, isFavoriteProvider, favoritesCountProvider;

export '../../features/auth/presentation/controllers/auth_controller.dart'
    show authProvider;

// isAuthenticatedProvider y authStateProvider vienen de firebase_providers
export 'firebase_providers.dart'
    show isAuthenticatedProvider, authStateProvider, firebaseAuthProvider;
