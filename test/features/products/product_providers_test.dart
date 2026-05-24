// =============================================================================
//  test/features/products/product_providers_test.dart
//
//  LAB 13 — PRUEBAS CON ProviderContainer
//  ─────────────────────────────────────────────────────────────────────────
//  Ejecutar: flutter test test/features/products/product_providers_test.dart -v
//
//  NOTA: Estas pruebas usan mocks manuales sin paquete adicional.
//  Los providers se sobreescriben con implementaciones de prueba.
// =============================================================================

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artesanias_andinas_lab13/core/database/app_database.dart';
import 'package:artesanias_andinas_lab13/features/products/domain/entities/product_entity.dart';
import 'package:artesanias_andinas_lab13/features/products/presentation/controllers/product_controller.dart';
import 'package:artesanias_andinas_lab13/features/favorites/presentation/controllers/favorite_controller.dart';
import 'package:artesanias_andinas_lab13/features/favorites/domain/entities/favorite_entity.dart';

// ─── Productos de prueba ─────────────────────────────────────────────────────
final _testProducts = [
  const ProductEntity(
    id: 1, name: 'Manta Qero', description: 'Textil andino',
    price: 180.0, category: ProductCategory.textiles,
    imageUrl: '', stock: 5, artisan: 'María Quispe', origin: 'Cusco',
  ),
  const ProductEntity(
    id: 2, name: 'Vasija Inca', description: 'Cerámica cusqueña',
    price: 120.0, category: ProductCategory.ceramica,
    imageUrl: '', stock: 3, artisan: 'Carlos Huamán', origin: 'Raqchi',
  ),
  const ProductEntity(
    id: 3, name: 'Collar Chakana', description: 'Joyería andina',
    price: 320.0, category: ProductCategory.joyeria,
    imageUrl: '', stock: 0, artisan: 'Ana Ccolque', origin: 'San Blas',
  ),
];

// ─── Stubs de controllers ────────────────────────────────────────────────────
class _StaticProductController
    extends AsyncNotifier<List<ProductEntity>> {
  @override
  Future<List<ProductEntity>> build() async => List.from(_testProducts);
}

class _EmptyFavoritesController
    extends AsyncNotifier<List<FavoriteEntity>> {
  @override
  Future<List<FavoriteEntity>> build() async => [];
}

// ─── Helper: crear BD en memoria (Lab 11) ────────────────────────────────────
AppDatabase createTestDatabase() =>
    AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  // ══════════════════════════════════════════════════════════════════════════
  //  GRUPO 1: selectedCategoryProvider
  // ══════════════════════════════════════════════════════════════════════════
  group('selectedCategoryProvider — StateProvider', () {
    late ProviderContainer container;
    setUp(() => container = ProviderContainer());
    tearDown(() => container.dispose());

    test('valor inicial debe ser null', () {
      expect(container.read(selectedCategoryProvider), isNull);
    });

    test('debe actualizar la categoría seleccionada', () {
      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.textiles;
      expect(container.read(selectedCategoryProvider),
          equals(ProductCategory.textiles));
    });

    test('debe limpiar el filtro asignando null', () {
      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.ceramica;
      container.read(selectedCategoryProvider.notifier).state = null;
      expect(container.read(selectedCategoryProvider), isNull);
    });

    test('cambiar categoría varias veces mantiene el último valor', () {
      for (final cat in ProductCategory.values) {
        container.read(selectedCategoryProvider.notifier).state = cat;
      }
      expect(container.read(selectedCategoryProvider),
          equals(ProductCategory.values.last));
    });
  });

  // ══════════════════════════════════════════════════════════════════════════
  //  GRUPO 2: filteredProductsProvider (derivado reactivo)
  // ══════════════════════════════════════════════════════════════════════════
  group('filteredProductsProvider — provider derivado', () {
    late ProviderContainer container;

    setUp(() => container = ProviderContainer(
      overrides: [
        productListProvider.overrideWith(_StaticProductController.new),
      ],
    ));
    tearDown(() => container.dispose());

    test('sin filtro retorna todos los productos', () async {
      await container.read(productListProvider.future);
      final filtered = container.read(filteredProductsProvider);
      expect(filtered.length, equals(3));
    });

    test('filtro textiles retorna solo textiles', () async {
      await container.read(productListProvider.future);
      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.textiles;
      final filtered = container.read(filteredProductsProvider);
      expect(filtered.length, equals(1));
      expect(filtered.first.category, equals(ProductCategory.textiles));
    });

    test('filtro ceramica retorna solo ceramica', () async {
      await container.read(productListProvider.future);
      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.ceramica;
      final filtered = container.read(filteredProductsProvider);
      expect(filtered.every((p) => p.category == ProductCategory.ceramica),
          isTrue);
    });

    test('filtro sin coincidencias retorna lista vacía', () async {
      await container.read(productListProvider.future);
      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.madera;
      expect(container.read(filteredProductsProvider), isEmpty);
    });

    test('cambiar filtro actualiza filteredProducts reactivamente', () async {
      await container.read(productListProvider.future);
      // Sin filtro: 3 productos
      expect(container.read(filteredProductsProvider).length, equals(3));
      // Con filtro: 1 producto
      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.joyeria;
      expect(container.read(filteredProductsProvider).length, equals(1));
      // Sin filtro de nuevo: 3 productos
      container.read(selectedCategoryProvider.notifier).state = null;
      expect(container.read(filteredProductsProvider).length, equals(3));
    });
  });

  // ══════════════════════════════════════════════════════════════════════════
  //  GRUPO 3: AsyncValue — los tres estados
  // ══════════════════════════════════════════════════════════════════════════
  group('AsyncValue — Loading, Data, Error', () {
    test('AsyncValue.loading() → isLoading true, sin datos', () {
      const v = AsyncValue<int>.loading();
      expect(v.isLoading, isTrue);
      expect(v.hasValue, isFalse);
      expect(v.valueOrNull, isNull);
    });

    test('AsyncValue.data() → hasValue true, valor accesible', () {
      const v = AsyncValue.data([1, 2, 3]);
      expect(v.hasValue, isTrue);
      expect(v.isLoading, isFalse);
      expect(v.valueOrNull, equals([1, 2, 3]));
    });

    test('AsyncValue.error() → hasError true, sin datos', () {
      final v = AsyncValue<int>.error(Exception('test'), StackTrace.current);
      expect(v.hasError, isTrue);
      expect(v.valueOrNull, isNull);
    });

    test('AsyncValue.when() invoca el callback correcto', () {
      expect(
        const AsyncValue.data(42).when(
          loading: () => 'loading',
          error: (_, __) => 'error',
          data: (v) => 'data:$v',
        ),
        equals('data:42'),
      );
      expect(
        const AsyncValue<int>.loading().when(
          loading: () => 'loading',
          error: (_, __) => 'error',
          data: (_) => 'data',
        ),
        equals('loading'),
      );
    });

    test('AsyncValue.guard() captura excepciones como AsyncError', () async {
      final result = await AsyncValue.guard<int>(
          () async => throw Exception('capturado'));
      expect(result.hasError, isTrue);
    });

    test('AsyncValue.guard() retorna AsyncData en éxito', () async {
      final result = await AsyncValue.guard<int>(() async => 42);
      expect(result.hasValue, isTrue);
      expect(result.valueOrNull, equals(42));
    });
  });

  // ══════════════════════════════════════════════════════════════════════════
  //  GRUPO 4: isFavoriteProvider y favoritesCountProvider
  // ══════════════════════════════════════════════════════════════════════════
  group('isFavoriteProvider y favoritesCountProvider', () {
    late ProviderContainer container;

    setUp(() => container = ProviderContainer(
      overrides: [
        favoritesProvider.overrideWith(_EmptyFavoritesController.new),
      ],
    ));
    tearDown(() => container.dispose());

    test('isFavoriteProvider retorna false si no hay favoritos', () {
      expect(container.read(isFavoriteProvider(1)), isFalse);
      expect(container.read(isFavoriteProvider(99)), isFalse);
    });

    test('favoritesCountProvider retorna 0 con lista vacía', () {
      expect(container.read(favoritesCountProvider), equals(0));
    });
  });

  // ══════════════════════════════════════════════════════════════════════════
  //  GRUPO 6: showOnlyPremiumProvider (Parte 6 — Tarea 5)
  //  Productos premium: precio > S/. 200
  //  En _testProducts: solo Collar Chakana (S/. 320) es premium.
  // ══════════════════════════════════════════════════════════════════════════
  group('showOnlyPremiumProvider — StateProvider', () {
    late ProviderContainer container;

    setUp(() => container = ProviderContainer(
      overrides: [
        productListProvider.overrideWith(_StaticProductController.new),
      ],
    ));
    tearDown(() => container.dispose());

    test('valor inicial debe ser false', () {
      expect(container.read(showOnlyPremiumProvider), isFalse);
    });

    test('activar el filtro premium cambia el estado a true', () {
      container.read(showOnlyPremiumProvider.notifier).state = true;
      expect(container.read(showOnlyPremiumProvider), isTrue);
    });

    test('desactivar el filtro premium vuelve a false', () {
      container.read(showOnlyPremiumProvider.notifier).state = true;
      container.read(showOnlyPremiumProvider.notifier).state = false;
      expect(container.read(showOnlyPremiumProvider), isFalse);
    });

    test('filtro premium solo muestra productos con precio > 200', () async {
      await container.read(productListProvider.future);
      container.read(showOnlyPremiumProvider.notifier).state = true;
      final filtered = container.read(filteredProductsProvider);
      // Solo Collar Chakana (S/. 320) es premium
      expect(filtered.length, equals(1));
      expect(filtered.every((p) => p.isPremium), isTrue);
    });

    test('filtro combinado categoría textiles + premium retorna lista vacía',
        () async {
      await container.read(productListProvider.future);
      // textiles: Manta Qero (S/. 180) — NO es premium
      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.textiles;
      container.read(showOnlyPremiumProvider.notifier).state = true;
      expect(container.read(filteredProductsProvider), isEmpty);
    });

    test('filtro combinado categoría joyeria + premium retorna 1 producto',
        () async {
      await container.read(productListProvider.future);
      // joyeria: Collar Chakana (S/. 320) — ES premium
      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.joyeria;
      container.read(showOnlyPremiumProvider.notifier).state = true;
      final filtered = container.read(filteredProductsProvider);
      expect(filtered.length, equals(1));
      expect(filtered.first.name, equals('Collar Chakana'));
    });
  });

  // ══════════════════════════════════════════════════════════════════════════
  //  GRUPO 7: filteredCountProvider (Parte 6 — Tarea 5)
  // ══════════════════════════════════════════════════════════════════════════
  group('filteredCountProvider — conteo en tiempo real', () {
    late ProviderContainer container;

    setUp(() => container = ProviderContainer(
      overrides: [
        productListProvider.overrideWith(_StaticProductController.new),
      ],
    ));
    tearDown(() => container.dispose());

    test('sin filtros retorna el total de productos (3)', () async {
      await container.read(productListProvider.future);
      expect(container.read(filteredCountProvider), equals(3));
    });

    test('con filtro premium retorna solo los productos premium (1)', () async {
      await container.read(productListProvider.future);
      container.read(showOnlyPremiumProvider.notifier).state = true;
      expect(container.read(filteredCountProvider), equals(1));
    });

    test('con filtro ceramica retorna solo productos de esa categoría (1)',
        () async {
      await container.read(productListProvider.future);
      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.ceramica;
      expect(container.read(filteredCountProvider), equals(1));
    });

    test('conteo actualiza reactivamente al cambiar filtros', () async {
      await container.read(productListProvider.future);
      // Sin filtro: 3
      expect(container.read(filteredCountProvider), equals(3));
      // Premium: 1
      container.read(showOnlyPremiumProvider.notifier).state = true;
      expect(container.read(filteredCountProvider), equals(1));
      // Sin filtro de nuevo: 3
      container.read(showOnlyPremiumProvider.notifier).state = false;
      expect(container.read(filteredCountProvider), equals(3));
    });
  });

  // ══════════════════════════════════════════════════════════════════════════
  //  GRUPO 5: Integración con Drift en memoria (Lab 11)
  // ══════════════════════════════════════════════════════════════════════════
  group('Integración Drift in-memory (Lab 11 + Lab 13)', () {
    late AppDatabase db;

    setUp(() => db = createTestDatabase());
    tearDown(() => db.close());

    test('FavoritesDao.addFavorite persiste en BD', () async {
      await db.favoritesDao.addFavorite(1, 'Manta Qero');
      final all = await db.favoritesDao.getAll();
      expect(all.length, equals(1));
      expect(all.first.productName, equals('Manta Qero'));
    });

    test('FavoritesDao.isFavorite retorna true/false correctamente', () async {
      await db.favoritesDao.addFavorite(1, 'Manta');
      expect(await db.favoritesDao.isFavorite(1), isTrue);
      expect(await db.favoritesDao.isFavorite(99), isFalse);
    });

    test('SyncQueueDao.enqueue guarda operación pending', () async {
      await db.syncQueueDao.enqueue(
        operation: 'INSERT',
        entityType: 'favorite',
        entityId: 1,
        payload: '{"product_id":1}',
      );
      final pending = await db.syncQueueDao.getPending();
      expect(pending.length, equals(1));
      expect(pending.first.status, equals('pending'));
      expect(pending.first.operation, equals('INSERT'));
    });

    test('SyncQueueDao.markDone cambia status a done', () async {
      await db.syncQueueDao.enqueue(
        operation: 'DELETE', entityType: 'favorite', entityId: 2,
      );
      final entries = await db.syncQueueDao.getPending();
      await db.syncQueueDao.markDone(entries.first.id);
      expect(await db.syncQueueDao.getPending(), isEmpty);
    });
  });
}
