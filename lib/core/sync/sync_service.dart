// ============================================================================
//  core/sync/sync_service.dart  (Lab 16)
//
//  Servicio de sincronización bidireccional Firestore ↔ Drift.
//  Patrón Cache-First + Write-Through:
//    • Lectura: siempre desde Drift (local), Firestore en background.
//    • Escritura: primero en Drift (garantía offline), luego a Firestore.
//    • Sin red: sync_queue retiene la operación hasta recuperar conexión.
// ============================================================================

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../database/app_database.dart';
import '../database/daos/sync_queue_dao.dart';
import '../../features/products/data/models/product_firestore_model.dart';

// ── Resultado de sincronización ───────────────────────────────────────────────

class SyncResult {
  final bool success;
  final int synchronized;
  final String? errorMessage;

  const SyncResult({
    required this.success,
    required this.synchronized,
    this.errorMessage,
  });

  factory SyncResult.empty() =>
      const SyncResult(success: true, synchronized: 0);

  factory SyncResult.success(int count) =>
      SyncResult(success: true, synchronized: count);

  factory SyncResult.failure(String message) =>
      SyncResult(success: false, synchronized: 0, errorMessage: message);

  bool get isEmpty => success && synchronized == 0;

  @override
  String toString() =>
      'SyncResult(success: $success, synchronized: $synchronized, error: $errorMessage)';
}

// ── SyncService ───────────────────────────────────────────────────────────────

class SyncService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final AppDatabase _database;
  final SyncQueueDao _syncQueueDao;
  final Connectivity _connectivity;

  const SyncService({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
    required AppDatabase database,
    required SyncQueueDao syncQueueDao,
    required Connectivity connectivity,
  })  : _firestore = firestore,
        _auth = auth,
        _database = database,
        _syncQueueDao = syncQueueDao,
        _connectivity = connectivity;

  String? get _uid => _auth.currentUser?.uid;

  Future<bool> _isOffline() async {
    final result = await _connectivity.checkConnectivity();
    return result.contains(ConnectivityResult.none) || result.isEmpty;
  }

  // ── Productos: Firestore → Drift ─────────────────────────────────────────

  /// Descarga todos los productos de Firestore y los guarda en Drift.
  /// Llamar al abrir la app y en pull-to-refresh.
  Future<SyncResult> syncProductsFromCloud() async {
    try {
      final snapshot = await _firestore.collection('products').get();
      final companions = snapshot.docs
          .map((doc) => ProductModelFirestoreExt.fromFirestore(doc)
              .toDriftCompanion())
          .toList();

      if (companions.isNotEmpty) {
        await _database.productsDao.insertProducts(companions);
      }

      return SyncResult.success(companions.length);
    } catch (e) {
      return SyncResult.failure(e.toString());
    }
  }

  /// Escucha cambios en Firestore en tiempo real y actualiza Drift.
  Stream<SyncResult> listenToProductChanges() {
    return _firestore.collection('products').snapshots().asyncMap(
      (snapshot) async {
        try {
          int synced = 0;
          for (final change in snapshot.docChanges) {
            if (change.type == DocumentChangeType.removed) {
              final id = int.tryParse(change.doc.id) ?? 0;
              if (id > 0) {
                await _database.productsDao.deleteProductById(id);
              }
            } else {
              final companion = ProductModelFirestoreExt.fromFirestore(change.doc)
                  .toDriftCompanion();
              await _database.productsDao.insertProduct(companion);
              synced++;
            }
          }
          return SyncResult.success(synced);
        } catch (e) {
          return SyncResult.failure(e.toString());
        }
      },
    );
  }

  // ── Favoritos: Drift → Firestore ─────────────────────────────────────────

  /// Sincroniza un favorito agregado a Firestore.
  Future<void> syncFavoriteToCloud(int productId, String productName) async {
    if (_uid == null) return;
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('favorites')
        .doc(productId.toString())
        .set({
      'productId': productId,
      'productName': productName,
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Elimina un favorito de Firestore.
  Future<void> removeFavoriteFromCloud(int productId) async {
    if (_uid == null) return;
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('favorites')
        .doc(productId.toString())
        .delete();
  }

  /// Descarga favoritos desde Firestore y los guarda en Drift.
  /// Llamar al iniciar sesión en un dispositivo nuevo.
  Future<SyncResult> syncFavoritesFromCloud() async {
    if (_uid == null) return SyncResult.failure('Usuario no autenticado');
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_uid)
          .collection('favorites')
          .get();

      int synced = 0;
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final productId = (data['productId'] as num?)?.toInt() ?? 0;
        final productName = data['productName'] as String? ?? '';
        if (productId > 0) {
          await _database.favoritesDao.addFavorite(productId, productName);
          synced++;
        }
      }
      return SyncResult.success(synced);
    } catch (e) {
      return SyncResult.failure(e.toString());
    }
  }

  // ── Órdenes: Drift → Firestore ────────────────────────────────────────────

  /// Sincroniza una orden pendiente a Firestore.
  Future<void> syncOrderToCloud(OrderItem order) async {
    if (_uid == null) return;
    final docRef = _firestore.collection('orders').doc();
    await docRef.set({
      'buyerId': order.buyerId,
      'artisanId': order.artisanId,
      'productId': order.productId,
      'productName': order.productName,
      'price': order.price,
      'quantity': order.quantity,
      'status': order.status,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await _database.ordersDao.markSynced(order.id, docRef.id);
  }

  // ── Foto de producto: URL → Firestore ────────────────────────────────────

  /// Guarda la URL de foto remota en Firestore bajo products/{productId}/imageUrl.
  /// Usa merge:true para no sobreescribir otros campos.
  Future<void> updateProductPhotoUrl(
      String productId, String photoUrl) async {
    await _firestore.collection('products').doc(productId).set(
      {
        'imageUrl': photoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  // ── Procesamiento de sync_queue ───────────────────────────────────────────

  /// Procesa todas las operaciones pendientes en la sync_queue.
  /// Llamar automáticamente al recuperar conectividad.
  Future<SyncResult> processSyncQueue() async {
    if (await _isOffline()) return SyncResult.failure('Sin conexión');

    final pending = await _syncQueueDao.getPending();
    int processed = 0;

    for (final item in pending) {
      try {
        switch (item.entityType) {
          case 'favorite':
            await _processFavoriteItem(item);
          case 'order':
            await _processOrderItem(item);
          default:
            break;
        }
        await _syncQueueDao.markDone(item.id);
        processed++;
      } catch (_) {
        await _syncQueueDao.incrementRetry(item.id);
      }
    }

    await _syncQueueDao.clearDone();
    return SyncResult.success(processed);
  }

  Future<void> _processFavoriteItem(SyncQueueItem item) async {
    if (_uid == null) return;
    final ref = _firestore
        .collection('users')
        .doc(_uid)
        .collection('favorites')
        .doc(item.entityId.toString());

    if (item.operation == 'INSERT') {
      final payload =
          item.payload != null ? json.decode(item.payload!) as Map : {};
      await ref.set({
        'productId': item.entityId,
        'productName': payload['product_name'] ?? '',
        'addedAt': FieldValue.serverTimestamp(),
      });
    } else if (item.operation == 'DELETE') {
      await ref.delete();
    }
  }

  Future<void> _processOrderItem(SyncQueueItem item) async {
    final order = await _database.ordersDao.getById(item.entityId);
    if (order != null) await syncOrderToCloud(order);
  }
}
