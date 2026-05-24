// =============================================================================
//  ARCHIVO: lib/features/products/data/repositories/product_repository_mock.dart
//
//  REPOSITORIO MOCKEADO — Capa Data
//  ─────────────────────────────────────────────────────────────────────────────
//  ¿POR QUÉ UN MOCK?
//
//  Un repositorio mockeado implementa el mismo contrato (interfaz) que el
//  repositorio real, pero devuelve datos estáticos/ficticios en lugar de
//  llamar a una API o base de datos real.
//
//  BENEFICIOS:
//  1. Desarrollar la UI y la lógica de negocio SIN necesitar backend listo
//  2. Correr pruebas unitarias sin red ni BD → rápidas y predecibles
//  3. Probar casos de error controlados (simular fallo de red, timeout, etc.)
//  4. Demostrar que el contrato (interfaz) funciona ANTES de la implementación
//
//  FLUJO DE DESARROLLO RECOMENDADO:
//    [Mock] → [Tests pasan] → [Impl real] → [Tests siguen pasando]
//
//  NOTA: Este archivo se ELIMINA o REEMPLAZA en producción por
//        ProductRepositoryImpl (que usa Dio + SQLite reales).
// =============================================================================

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../models/product_model.dart';

/// Implementación mockeada del contrato [ProductRepository].
///
/// Implementa TODOS los métodos del contrato con datos ficticios.
/// Es completamente intercambiable con [ProductRepositoryImpl].
class ProductRepositoryMock implements ProductRepository {

  // ══════════════════════════════════════════════════════════════════════════
  //  DATOS DE PRUEBA ── Artesanías cusqueñas ficticias
  //  Representan la respuesta que daría una API real.
  // ══════════════════════════════════════════════════════════════════════════

  /// Lista estática de productos de prueba.
  /// En un mock más sofisticado, estos datos vendrían de un JSON local.
  static final List<ProductModel> _mockProducts = [
    const ProductModel(
      id: 1,
      name: 'Manta Qero Tradicional',
      description: 'Manta tejida a mano con lana de alpaca merino, '
          'con diseños geométricos ancestrales de la comunidad Q\'ero. '
          'Ideal para el frío andino y como pieza decorativa.',
      price: 180.0,
      category: 'textiles',
      imageUrl: 'https://picsum.photos/seed/manta/400/400',
      stock: 12,
      artisan: 'María Quispe Mamani',
      origin: 'Q\'ero, Paucartambo',
    ),
    const ProductModel(
      id: 2,
      name: 'Chullu Andino Premium',
      description: 'Gorro tejido a dos agujas con alpaca superfina. '
          'Incluye orejeras y pompón decorativo. Diseños inspirados '
          'en los tocados incaicos del Tahuantinsuyo.',
      price: 85.0,
      category: 'textiles',
      imageUrl: 'https://picsum.photos/seed/chullu/400/400',
      stock: 8,
      artisan: 'Rosa Condori Huanca',
      origin: 'Chinchero, Urubamba',
    ),
    const ProductModel(
      id: 3,
      name: 'Vasija Inca Replica',
      description: 'Cerámica utilitaria y decorativa elaborada con técnicas '
          'precolombinas. Arcilla local cocida en horno artesanal y '
          'pintada con pigmentos naturales de la región.',
      price: 120.0,
      category: 'ceramica',
      imageUrl: 'https://picsum.photos/seed/vasija/400/400',
      stock: 5,
      artisan: 'Carlos Huamán Ccoa',
      origin: 'Raqchi, Canchis',
    ),
    const ProductModel(
      id: 4,
      name: 'Plato Decorativo Pisac',
      description: 'Plato de cerámica con escenas del mercado de Pisac. '
          'Pintado a mano con colores vivos. Diámetro 30 cm. '
          'No apto para microondas. Exclusivo para decoración.',
      price: 65.0,
      category: 'ceramica',
      imageUrl: 'https://picsum.photos/seed/plato/400/400',
      stock: 20,
      artisan: 'Lucía Ttito Soto',
      origin: 'Pisac, Calca',
    ),
    const ProductModel(
      id: 5,
      name: 'Collar Plata Chakana',
      description: 'Collar de plata 925 con dije en forma de Chakana '
          '(Cruz Andina). Simboliza la cosmovisión andina: '
          'los tres mundos, Hanan Pacha, Kay Pacha y Uku Pacha.',
      price: 320.0,
      category: 'joyeria',
      imageUrl: 'https://picsum.photos/seed/collar/400/400',
      stock: 3,
      artisan: 'Efraín Yupanqui Flores',
      origin: 'San Blas, Cusco',
    ),
    const ProductModel(
      id: 6,
      name: 'Aretes Turquesa Andina',
      description: 'Aretes con piedra turquesa natural y plata trabajada '
          'a mano. Diseño inspirado en los mosaicos del Cusco imperial. '
          'Incluye certificado de autenticidad del artesano.',
      price: 210.0,
      category: 'joyeria',
      imageUrl: 'https://picsum.photos/seed/aretes/400/400',
      stock: 7,
      artisan: 'Ana Ccolque Mamani',
      origin: 'Mercado San Blas, Cusco',
    ),
    const ProductModel(
      id: 7,
      name: 'Retablo Ayacuchano Andino',
      description: 'Retablo de madera tallada y pintada representando '
          'una escena de cosecha en los andes. Pieza única de colección. '
          'Dimensiones: 25×20×10 cm.',
      price: 450.0,
      category: 'madera',
      imageUrl: 'https://picsum.photos/seed/retablo/400/400',
      stock: 2,
      artisan: 'Jorge Mendoza Pilco',
      origin: 'San Jerónimo, Cusco',
    ),
    const ProductModel(
      id: 8,
      name: 'Marco Tallado Floral',
      description: 'Marco para foto de madera de cedro tallado a mano '
          'con motivos florales andinos. Para fotografía 4×6 pulgadas. '
          'Acabado con barniz natural.',
      price: 75.0,
      category: 'madera',
      imageUrl: 'https://picsum.photos/seed/marco/400/400',
      stock: 15,
      artisan: 'Pedro Quispe Auccapuma',
      origin: 'Ollantaytambo, Urubamba',
    ),
    const ProductModel(
      id: 9,
      name: 'Lienzo Valle Sagrado',
      description: 'Pintura al óleo sobre lienzo representando el Valle '
          'Sagrado de los Incas. Estilo costumbrista cusqueño. '
          'Firmado por el artista. 50×70 cm.',
      price: 550.0,
      category: 'pintura',
      imageUrl: 'https://picsum.photos/seed/lienzo/400/400',
      stock: 1,
      artisan: 'Roberto Inca Palomino',
      origin: 'Cusco',
    ),
    const ProductModel(
      id: 10,
      name: 'Acuarela Mercado de Pisac',
      description: 'Acuarela original capturando el colorido mercado '
          'dominical de Pisac. Montada en passepartout. '
          'Incluye certificado de autenticidad. 30×40 cm.',
      price: 280.0,
      category: 'pintura',
      imageUrl: 'https://picsum.photos/seed/acuarela/400/400',
      stock: 0, // ← Sin stock: para probar la regla isAvailable
      artisan: 'Carmen Zapata Ñaupa',
      origin: 'Pisac, Calca',
    ),
    const ProductModel(
      id: 11,
      name: 'Escultura del Niño Manuelito',
      price: 350.0,
      category: 'ceramica', 
      description: 'Tradicional escultura religiosa cusqueña con cuello alargado, elaborada en pasta de arroz y tela encolada, estilo único del histórico barrio de artesanos.',
      imageUrl: 'https://picsum.photos/seed/manuelito/400/400',
      stock: 2,
      artisan: 'Familia Mendívil',
      origin: 'Barrio de San Blas, Cusco',
    ),
    const ProductModel(
      id: 12,
      name: 'Camino de Mesa Pallay Awaska',
      price: 220.0,
      category: 'textiles',
      description: 'Fino textil tejido a mano en telar de cintura. Utiliza lana de oveja hilada a mano y tintes naturales con iconografía geométrica (Pallay).',
      imageUrl: 'https://picsum.photos/seed/chinchero/400/400',
      stock: 5,
      artisan: 'Asociación de Tejedoras de Chinchero',
      origin: 'Chinchero, Urubamba, Cusco',
    ),
  ];

  // ══════════════════════════════════════════════════════════════════════════
  //  IMPLEMENTACIÓN DEL CONTRATO
  //  Cada método implementa el mismo "signature" que la interfaz,
  //  pero usa los datos locales en lugar de la red o BD.
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Future<Either<Failure, List<ProductEntity>>> getProducts() async {
    // Simular latencia de red (realismo para el estudiante)
    await Future.delayed(const Duration(milliseconds: 500));

    final entities = _mockProducts.map((m) => m.toEntity()).toList();
    return Right(entities);

    // ── Para simular un ERROR de red, comentar las líneas anteriores
    //    y descomentar la siguiente:
    // return Left(ServerFailure(message: 'Timeout de red simulado'));
  }

  @override
  Future<Either<Failure, ProductEntity>> getProductById(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));

    try {
      final model = _mockProducts.firstWhere((m) => m.id == id);
      return Right(model.toEntity());
    } catch (_) {
      return Left(NotFoundFailure(
        message: 'Producto #$id no encontrado en el mock',
      ));
    }
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> searchProducts(
      String query) async {
    await Future.delayed(const Duration(milliseconds: 200));

    if (query.trim().isEmpty) return const Right([]);

    final q = query.toLowerCase();
    final results = _mockProducts
        .where((m) =>
            m.name.toLowerCase().contains(q) ||
            m.description.toLowerCase().contains(q) ||
            m.artisan.toLowerCase().contains(q) ||
            m.origin.toLowerCase().contains(q))
        .map((m) => m.toEntity())
        .toList();

    return Right(results);
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> getProductsByCategory(
      ProductCategory category) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final results = _mockProducts
        .where((m) => m.category == category.name)
        .map((m) => m.toEntity())
        .toList();

    return Right(results);
  }

  @override
  Future<Either<Failure, void>> cacheProducts(
      List<ProductEntity> products) async {
    // En el mock no hacemos nada (no hay BD real)
    // Simplemente simulamos que el guardado fue exitoso
    await Future.delayed(const Duration(milliseconds: 100));
    return const Right(null);
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  MÉTODOS AUXILIARES (solo para facilitar los tests)
  // ══════════════════════════════════════════════════════════════════════════

  /// Retorna la lista cruda de modelos para los tests.
  static List<ProductModel> get mockModels => List.unmodifiable(_mockProducts);

  /// Retorna la lista de entidades para los tests.
  static List<ProductEntity> get mockEntities =>
      _mockProducts.map((m) => m.toEntity()).toList();
}
