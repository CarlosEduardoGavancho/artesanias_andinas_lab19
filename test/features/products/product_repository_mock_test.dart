// =============================================================================
//  ARCHIVO: test/features/products/product_repository_mock_test.dart
//
//  PRUEBAS UNITARIAS del Repositorio Mockeado y los DTOs
//  ─────────────────────────────────────────────────────────────────────────────
//  CÓMO EJECUTAR:
//    flutter test test/features/products/product_repository_mock_test.dart
//    flutter test --coverage   (para reporte de cobertura)
//
//  ORGANIZACIÓN:
//    • group('ProductModel DTO') → prueba serialización/deserialización
//    • group('ProductRepositoryMock') → prueba el contrato del repositorio
//    • group('Reglas de Negocio') → prueba las entidades del Domain
// =============================================================================

import 'package:flutter_test/flutter_test.dart';

// Importar los archivos bajo prueba
// (ajustar el package name al real del proyecto)
import 'package:artesanias_andinas_lab13/features/products/data/models/product_model.dart';
import 'package:artesanias_andinas_lab13/features/products/data/repositories/product_repository_mock.dart';
import 'package:artesanias_andinas_lab13/features/products/domain/entities/product_entity.dart';
import 'package:artesanias_andinas_lab13/core/errors/failures.dart';

void main() {

  // ══════════════════════════════════════════════════════════════════════════
  //  GRUPO 1: Pruebas del DTO (ProductModel)
  //  Verificamos que la serialización y conversión al dominio funcionen.
  // ══════════════════════════════════════════════════════════════════════════
  group('ProductModel — DTO (Serialización y Conversión)', () {

    // Datos de prueba
    const tJson = {
      'id': 1,
      'title': 'Manta Qero Tradicional',
      'description': 'Manta tejida a mano con lana de alpaca',
      'price': 180.0,
      'category': 'textiles',
      'image': 'https://example.com/manta.jpg',
    };

    const tModel = ProductModel(
      id: 1,
      name: 'Manta Qero Tradicional',
      description: 'Manta tejida a mano con lana de alpaca',
      price: 180.0,
      category: 'textiles',
      imageUrl: 'https://example.com/manta.jpg',
      stock: 15,
      artisan: 'Artesano Andino',
      origin: 'Cusco',
    );

    test('fromJson() debe construir un ProductModel desde JSON de la API', () {
      // Arrange: el JSON viene de FakeStore API (usa 'title' en vez de 'name')
      // Act
      final result = ProductModel.fromJson(tJson);
      // Assert
      expect(result.id, equals(1));
      expect(result.name, equals('Manta Qero Tradicional'));
      expect(result.price, equals(180.0));
      expect(result.category, equals('textiles'));
    });

    test('toJson() debe serializar correctamente el modelo', () {
      final json = tModel.toJson();
      expect(json['id'], equals(1));
      expect(json['name'], equals('Manta Qero Tradicional'));
      expect(json['price'], equals(180.0));
    });

    test('toEntity() debe convertir el modelo en una ProductEntity válida', () {
      final entity = tModel.toEntity();
      // La entidad es del dominio, sin conocimiento de JSON
      expect(entity, isA<ProductEntity>());
      expect(entity.id, equals(1));
      expect(entity.name, equals('Manta Qero Tradicional'));
      expect(entity.category, equals(ProductCategory.textiles));
      expect(entity.formattedPrice, equals('S/. 180.00'));
    });

    test('fromEntity() debe crear un modelo desde una entidad del dominio', () {
      final entity = tModel.toEntity();
      final modelFromEntity = ProductModel.fromEntity(entity);
      expect(modelFromEntity.id, equals(entity.id));
      expect(modelFromEntity.name, equals(entity.name));
      expect(modelFromEntity.price, equals(entity.price));
    });

    test('fromMap() debe construir desde un mapa de SQLite', () {
      final map = {
        'id': 2,
        'name': 'Vasija Inca',
        'description': 'Cerámica artesanal',
        'price': 120.0,
        'category': 'ceramica',
        'imageUrl': 'https://example.com/vasija.jpg',
        'stock': 5,
        'artisan': 'Carlos Huamán',
        'origin': 'Raqchi',
        'cachedAt': DateTime.now().millisecondsSinceEpoch,
      };
      final model = ProductModel.fromMap(map);
      expect(model.id, equals(2));
      expect(model.name, equals('Vasija Inca'));
    });

    test('Categorías de la API deben mapearse al enum del dominio', () {
      // FakeStore usa "jewelery" (con error ortográfico)
      final jsonJewelry = {...tJson, 'category': 'jewelery'};
      final model = ProductModel.fromJson(jsonJewelry);
      final entity = model.toEntity();
      expect(entity.category, equals(ProductCategory.joyeria));
    });
  });

  // ══════════════════════════════════════════════════════════════════════════
  //  GRUPO 2: Pruebas del Repositorio Mockeado
  //  Verificamos que el contrato se cumple con los datos ficticios.
  // ══════════════════════════════════════════════════════════════════════════
  group('ProductRepositoryMock — Contrato del Repositorio', () {

    late ProductRepositoryMock repository;

    // Se ejecuta antes de CADA test
    setUp(() {
      repository = ProductRepositoryMock();
    });

    // ── getProducts ────────────────────────────────────────────────────────
    group('getProducts()', () {
      test('debe retornar Right con lista de productos mockeados', () async {
        final result = await repository.getProducts();
        // Verificar que retorna Right (éxito)
        expect(result.isRight(), isTrue);
        // Extraer los datos
        final products = result.getOrElse(() => []);
        expect(products, isNotEmpty);
        expect(products.length, equals(12)); // 12 productos mock
      });

      test('los productos retornados deben ser ProductEntity (no ProductModel)',
          () async {
        final result = await repository.getProducts();
        final products = result.getOrElse(() => []);
        // Verificar tipo correcto: entidades, no modelos
        for (final product in products) {
          expect(product, isA<ProductEntity>());
        }
      });

      test('el resultado debe ser Either<Failure, List<ProductEntity>>', () async {
        // Verificar el tipo del resultado
        final result = await repository.getProducts();
        result.fold(
          (failure) => fail('No debería retornar un Failure'),
          (products) => expect(products, isA<List<ProductEntity>>()),
        );
      });
    });

    // ── getProductById ─────────────────────────────────────────────────────
    group('getProductById()', () {
      test('debe retornar Right(ProductEntity) para un id existente', () async {
        final result = await repository.getProductById(1);
        expect(result.isRight(), isTrue);
        final product = result.getOrElse(() => throw Exception());
        expect(product.id, equals(1));
        expect(product.name, equals('Manta Qero Tradicional'));
      });

      test('debe retornar Left(NotFoundFailure) para un id inexistente',
          () async {
        final result = await repository.getProductById(9999);
        expect(result.isLeft(), isTrue);
        result.fold(
          (failure) => expect(failure, isA<NotFoundFailure>()),
          (_) => fail('Debería haber retornado un Failure'),
        );
      });
    });

    // ── searchProducts ─────────────────────────────────────────────────────
    group('searchProducts()', () {
      test('debe retornar productos que coincidan con la búsqueda', () async {
        final result = await repository.searchProducts('manta');
        final products = result.getOrElse(() => []);
        expect(products, isNotEmpty);
        expect(
          products.every((p) =>
              p.name.toLowerCase().contains('manta') ||
              p.description.toLowerCase().contains('manta')),
          isTrue,
        );
      });

      test('debe retornar lista vacía para búsqueda sin resultados', () async {
        final result = await repository.searchProducts('xyz_no_existe');
        final products = result.getOrElse(() => []);
        expect(products, isEmpty);
      });

      test('debe retornar lista vacía si query está vacío', () async {
        final result = await repository.searchProducts('');
        final products = result.getOrElse(() => []);
        expect(products, isEmpty);
      });

      test('búsqueda por artesano debe funcionar', () async {
        final result = await repository.searchProducts('Quispe');
        final products = result.getOrElse(() => []);
        expect(products, isNotEmpty);
      });
    });

    // ── getProductsByCategory ──────────────────────────────────────────────
    group('getProductsByCategory()', () {
      test('debe retornar solo productos de la categoría especificada',
          () async {
        final result = await repository
            .getProductsByCategory(ProductCategory.textiles);
        final products = result.getOrElse(() => []);
        expect(products, isNotEmpty);
        for (final p in products) {
          expect(p.category, equals(ProductCategory.textiles));
        }
      });

      test('debe retornar lista vacía para categoría sin productos', () async {
        // 'otro' no tiene productos mock
        final result = await repository
            .getProductsByCategory(ProductCategory.otro);
        final products = result.getOrElse(() => []);
        expect(products, isEmpty);
      });
    });

    // ── cacheProducts ──────────────────────────────────────────────────────
    group('cacheProducts()', () {
      test('debe retornar Right(void) sin errores', () async {
        final entities = ProductRepositoryMock.mockEntities;
        final result = await repository.cacheProducts(entities);
        expect(result.isRight(), isTrue);
      });
    });
  });

  // ══════════════════════════════════════════════════════════════════════════
  //  GRUPO 3: Reglas de Negocio en las Entidades
  //  Verificamos que la lógica de negocio funcione correctamente.
  // ══════════════════════════════════════════════════════════════════════════
  group('ProductEntity — Reglas de Negocio', () {

    const entityConStock = ProductEntity(
      id: 1, name: 'Test', description: '', price: 250.0,
      category: ProductCategory.joyeria, imageUrl: '', stock: 5,
      artisan: 'Artesano', origin: 'Cusco',
    );
    const entitySinStock = ProductEntity(
      id: 2, name: 'Test 2', description: '', price: 50.0,
      category: ProductCategory.textiles, imageUrl: '', stock: 0,
      artisan: 'Artesano', origin: 'Cusco',
    );

    test('isAvailable debe ser true si stock > 0', () {
      expect(entityConStock.isAvailable, isTrue);
    });

    test('isAvailable debe ser false si stock == 0', () {
      expect(entitySinStock.isAvailable, isFalse);
    });

    test('isPremium debe ser true si precio > S/. 200', () {
      expect(entityConStock.isPremium, isTrue);
    });

    test('isPremium debe ser false si precio <= S/. 200', () {
      expect(entitySinStock.isPremium, isFalse);
    });

    test('formattedPrice debe incluir prefijo S/.', () {
      expect(entityConStock.formattedPrice, equals('S/. 250.00'));
      expect(entitySinStock.formattedPrice, equals('S/. 50.00'));
    });

    test('copyWith debe crear nueva entidad con campo modificado', () {
      final updated = entityConStock.copyWith(stock: 0);
      expect(updated.isAvailable, isFalse);
      expect(updated.name, equals(entityConStock.name)); // resto igual
    });

    test('dos entidades con mismo id y nombre deben ser iguales (Equatable)',
        () {
      const entity1 = ProductEntity(
        id: 99, name: 'Mismo', description: 'A', price: 100.0,
        category: ProductCategory.ceramica, imageUrl: '', stock: 1,
        artisan: 'Art', origin: 'Cusco',
      );
      const entity2 = ProductEntity(
        id: 99, name: 'Mismo', description: 'B', price: 100.0,
        category: ProductCategory.ceramica, imageUrl: '', stock: 1,
        artisan: 'Art', origin: 'Cusco',
      );
      expect(entity1, equals(entity2));
    });
  });
}
