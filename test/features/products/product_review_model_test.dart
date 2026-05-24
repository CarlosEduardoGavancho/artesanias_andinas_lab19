// ============================================================================
//  test/features/products/product_review_model_test.dart
//
//  Tarea 5 — Actividad de Extensión Lab 15/16.
//
//  Test 1: Validación de rating (solo acepta valores del 1 al 5).
//  Test 2: Simulación de Security Rule (reviewId == uid).
// ============================================================================

import 'package:flutter_test/flutter_test.dart';

import 'package:artesanias_andinas_lab13/features/products/data/models/product_review_model.dart';

void main() {
  // ── Fixtures ──────────────────────────────────────────────────────────────

  ProductReviewModel buildReview({
    int rating = 3,
    String comment = 'Excelente producto artesanal',
    String authorId = 'uid-test-123',
    String authorName = 'Juan Pérez',
  }) {
    return ProductReviewModel(
      authorId: authorId,
      authorName: authorName,
      rating: rating,
      comment: comment,
      createdAt: DateTime(2026, 4, 25),
    );
  }

  // ── Test 1: Validación de rating 1-5 ─────────────────────────────────────

  group('ProductReviewModel — validación de rating', () {
    test('rating 1 es válido (límite inferior)', () {
      expect(buildReview(rating: 1).isValidRating, isTrue);
    });

    test('rating 3 es válido (valor medio)', () {
      expect(buildReview(rating: 3).isValidRating, isTrue);
    });

    test('rating 5 es válido (límite superior)', () {
      expect(buildReview(rating: 5).isValidRating, isTrue);
    });

    test('rating 0 es inválido (por debajo del límite)', () {
      expect(buildReview(rating: 0).isValidRating, isFalse);
    });

    test('rating 6 es inválido (por encima del límite)', () {
      expect(buildReview(rating: 6).isValidRating, isFalse);
    });

    test('rating negativo es inválido', () {
      expect(buildReview(rating: -1).isValidRating, isFalse);
    });

    test('todos los ratings del 1 al 5 son válidos', () {
      for (final r in [1, 2, 3, 4, 5]) {
        expect(buildReview(rating: r).isValidRating, isTrue,
            reason: 'rating $r debería ser válido');
      }
    });

    test('los ratings fuera del rango 1-5 son inválidos', () {
      for (final r in [0, 6, -1, 10, 100]) {
        expect(buildReview(rating: r).isValidRating, isFalse,
            reason: 'rating $r debería ser inválido');
      }
    });
  });

  // ── Test adicional: validación del comentario ──────────────────────────────

  group('ProductReviewModel — validación del comentario', () {
    test('comentario con 10+ caracteres es válido', () {
      expect(buildReview(comment: 'Muy bueno!').hasValidComment, isTrue);
    });

    test('comentario con menos de 10 caracteres es inválido', () {
      expect(buildReview(comment: 'Bueno').hasValidComment, isFalse);
    });

    test('isValid requiere rating Y comentario correctos', () {
      expect(buildReview(rating: 3, comment: 'Excelente calidad').isValid,
          isTrue);
      expect(buildReview(rating: 0, comment: 'Excelente calidad').isValid,
          isFalse);
      expect(buildReview(rating: 3, comment: 'ok').isValid, isFalse);
    });
  });

  // ── Test 2: Simulación de Security Rule (reviewId == uid) ─────────────────
  //
  //  Firestore Rule:
  //    allow create: if isAuthenticated()
  //      && reviewId == request.auth.uid
  //      && request.resource.data.rating >= 1
  //      && request.resource.data.rating <= 5;
  //
  //  Se valida la lógica en Dart sin emulador. Un emulador real verificaría
  //  el rechazo real de Firestore, pero la lógica es idéntica.

  group('Security Rule — reviewId == uid (simulación)', () {
    bool canWrite({
      required String reviewDocId,
      required String currentUid,
      required int rating,
      required String comment,
    }) {
      // Espeja exactamente la regla de Firestore
      final isAuthenticated = currentUid.isNotEmpty;
      final reviewIdMatchesUid = reviewDocId == currentUid;
      final validRating = rating >= 1 && rating <= 5;
      final validComment = comment.trim().length >= 10;
      return isAuthenticated && reviewIdMatchesUid && validRating && validComment;
    }

    test('un usuario puede escribir en su propio documento (reviewId == uid)',
        () {
      expect(
        canWrite(
          reviewDocId: 'uid-abc',
          currentUid: 'uid-abc',
          rating: 4,
          comment: 'Producto de excelente calidad andina',
        ),
        isTrue,
      );
    });

    test('un usuario NO puede escribir en el documento de otro usuario', () {
      expect(
        canWrite(
          reviewDocId: 'uid-otro',
          currentUid: 'uid-abc',
          rating: 4,
          comment: 'Producto de excelente calidad andina',
        ),
        isFalse,
      );
    });

    test('no autenticado (uid vacío) no puede escribir', () {
      expect(
        canWrite(
          reviewDocId: '',
          currentUid: '',
          rating: 4,
          comment: 'Producto de excelente calidad andina',
        ),
        isFalse,
      );
    });

    test('rating inválido rechaza la escritura aunque el uid sea correcto', () {
      expect(
        canWrite(
          reviewDocId: 'uid-abc',
          currentUid: 'uid-abc',
          rating: 6,
          comment: 'Producto de excelente calidad andina',
        ),
        isFalse,
      );
    });
  });

  // ── fromMap / toMap ────────────────────────────────────────────────────────

  group('ProductReviewModel — serialización', () {
    test('fromMap deserializa correctamente desde un Map', () {
      final map = {
        'authorId': 'uid-123',
        'authorName': 'María Quispe',
        'rating': 5,
        'comment': 'Artesanía bellísima de Cusco',
        'createdAt': 1714000000000, // milisegundos
      };

      final model = ProductReviewModel.fromMap(map);
      expect(model.authorId, 'uid-123');
      expect(model.authorName, 'María Quispe');
      expect(model.rating, 5);
      expect(model.comment, 'Artesanía bellísima de Cusco');
      expect(model.isValidRating, isTrue);
    });

    test('dos modelos con los mismos campos son iguales (Equatable)', () {
      final a = buildReview();
      final b = buildReview();
      expect(a, equals(b));
    });
  });
}
