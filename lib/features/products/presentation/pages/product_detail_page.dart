// ============================================================================
//  features/products/presentation/pages/product_detail_page.dart
//  Lab 18 + Extensión:
//    • Botón "Añadir foto" → diálogo (cámara/galería) → CameraPage con upload.
//    • Tras la subida, guarda URL en Firestore (SyncService) y la muestra con
//      CachedNetworkImage.
// ============================================================================

import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';


import '../../../../core/di/injection_container.dart';
import '../../../../core/sync/sync_service.dart';
import '../../domain/entities/product_entity.dart';
import '../controllers/product_controller.dart';
import '../../../favorites/presentation/controllers/favorite_controller.dart';
import '../../../camera/presentation/controllers/camera_controller.dart';
import '../../../camera/domain/entities/captured_photo_entity.dart';

class ProductDetailPage extends ConsumerStatefulWidget {
  final int productId;
  const ProductDetailPage({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  /// URL remota devuelta tras subir a Firebase Storage.
  String? _uploadedPhotoUrl;

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productDetailProvider(widget.productId));
    final favoritesState = ref.watch(favoritesProvider);
    final cameraState = ref.watch(cameraProvider);

    // Mostrar SnackBar en error de cámara
    ref.listen<CameraState>(cameraProvider, (prev, next) {
      if (next.status == CameraStatus.error) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(next.errorMessage ?? 'Error de cámara'),
          backgroundColor: Colors.red,
        ));
      }
    });

    // Obtener el producto para el FAB (disponible solo cuando hay datos)
    final product = productState.valueOrNull;

    return Scaffold(
      // ── Lab 19: botón flotante "Preguntar a Tupac" ───────────────────────
      floatingActionButton: product != null
          ? FloatingActionButton.extended(
              onPressed: () => context.push(
                '/chat',
                extra: {
                  'productContext':
                      '${product.name}: ${product.description}',
                  'productName': product.name,
                },
              ),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Preguntar a Tupac'),
              backgroundColor: Colors.blue,
            )
          : null,
      body: productState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (product) {
          final isFavorite = favoritesState.valueOrNull
                  ?.any((f) => f.productId == product.id) ??
              false;
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    product.name,
                    style: const TextStyle(fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  background: _buildImage(
                    product.imageUrl,
                    localPhoto: cameraState.photo,
                    remoteUrl: _uploadedPhotoUrl,
                  ),
                ),
                actions: [
                  // ── Botón Añadir foto ─────────────────────────────────
                  IconButton(
                    icon: cameraState.status == CameraStatus.capturing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.add_a_photo),
                    tooltip: 'Añadir foto al producto',
                    onPressed: cameraState.status == CameraStatus.capturing
                        ? null
                        : () => _showPhotoOptionsDialog(context, product),
                  ),
                  // ── Botón favorito ────────────────────────────────────
                  IconButton(
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.white,
                    ),
                    onPressed: () =>
                        _toggleFavorite(ref, product, isFavorite),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Banner de foto local capturada ─────────────────
                      if (cameraState.photo != null &&
                          _uploadedPhotoUrl == null)
                        _CapturedPhotoBanner(
                          photo: cameraState.photo!,
                          onClear: () =>
                              ref.read(cameraProvider.notifier).reset(),
                        ),

                      // ── Banner de foto subida a la nube ───────────────
                      if (_uploadedPhotoUrl != null)
                        _UploadedPhotoBanner(
                          url: _uploadedPhotoUrl!,
                          onClear: () =>
                              setState(() => _uploadedPhotoUrl = null),
                        ),

                      // Precio y stock
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            product.formattedPrice,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  color: const Color(0xFF8B4513),
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Chip(
                            label: Text(product.stockStatus),
                            backgroundColor: product.isAvailable
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Categoría y premium
                      Wrap(
                        spacing: 8,
                        children: [
                          Chip(label: Text(product.category.label)),
                          if (product.isPremium)
                            const Chip(
                              label: Text('✦ Premium'),
                              backgroundColor: Color(0xFFFFF9C4),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Artesano y origen
                      _InfoRow(
                          icon: Icons.person,
                          label: 'Artesano',
                          value: product.artisan),
                      _InfoRow(
                          icon: Icons.location_on,
                          label: 'Origen',
                          value: product.origin),
                      const Divider(height: 32),

                      // Descripción
                      Text(
                        'Descripción',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.description,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 32),

                      // Botón de compra
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: product.isAvailable ? () {} : null,
                          icon: const Icon(Icons.shopping_cart),
                          label: Text(product.isAvailable
                              ? 'Agregar al carrito'
                              : 'Sin stock'),
                          style: ElevatedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Diálogo de opciones ─────────────────────────────────────────────────
  void _showPhotoOptionsDialog(BuildContext context, ProductEntity product) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Indicador de arrastre
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Text(
                'Añadir foto al producto',
                style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              // Opción 1: Tomar foto con cámara
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF1976D2),
                  child: Icon(Icons.camera_alt, color: Colors.white),
                ),
                title: const Text('Tomar foto'),
                subtitle: const Text('Usar la cámara del dispositivo'),
                onTap: () {
                  Navigator.of(context).pop();
                  _openCamera(source: 'camera', product: product);
                },
              ),
              // Opción 2: Seleccionar de galería
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF388E3C),
                  child: Icon(Icons.photo_library, color: Colors.white),
                ),
                title: const Text('Seleccionar de galería'),
                subtitle:
                    const Text('Elegir una foto existente del dispositivo'),
                onTap: () {
                  Navigator.of(context).pop();
                  _openCamera(source: 'gallery', product: product);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  /// Navega a CameraPage y, si vuelve con una URL, la guarda en Firestore
  /// y actualiza el estado local.
  Future<void> _openCamera({
    required String source,
    required ProductEntity product,
  }) async {
    final result = await context.push<String>(
      '/camera',
      extra: {
        'productId': product.id.toString(),
        'source': source,
      },
    );

    if (result != null && mounted) {
      // Guardar URL en Firestore usando SyncService
      try {
        await sl<SyncService>()
            .updateProductPhotoUrl(product.id.toString(), result);
      } catch (_) {
        // Si falla Firestore, la URL local sigue siendo válida para mostrar
      }

      // Actualizar UI local
      setState(() => _uploadedPhotoUrl = result);

      // Limpiar estado del provider de cámara
      ref.read(cameraProvider.notifier).reset();
    }
  }

  // ── Imagen del producto — prioridad: remota > local > URL producto ──────
  Widget _buildImage(
    String url, {
    CapturedPhotoEntity? localPhoto,
    String? remoteUrl,
  }) {
    // 1️⃣ URL remota (subida a Storage) — máxima prioridad
    if (remoteUrl != null && remoteUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: remoteUrl,
        fit: BoxFit.cover,
        placeholder: (_, __) =>
            const Center(child: CircularProgressIndicator()),
        errorWidget: (_, __, ___) => Container(
          color: Colors.brown.shade100,
          child: const Icon(Icons.broken_image, size: 64),
        ),
      );
    }

    // 2️⃣ Foto local capturada (pre-subida)
    if (localPhoto != null) {
      return Image.file(
        File(localPhoto.localPath),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: Colors.brown.shade100,
          child: const Icon(Icons.broken_image, size: 64),
        ),
      );
    }

    // 3️⃣ URL original del producto
    if (url.isEmpty) {
      return Container(
        color: Colors.brown.shade100,
        child: const Icon(Icons.image, size: 64, color: Colors.brown),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.contain,
      placeholder: (_, __) =>
          const Center(child: CircularProgressIndicator()),
      errorWidget: (_, __, ___) => Container(
        color: Colors.brown.shade100,
        child: const Icon(Icons.broken_image, size: 64),
      ),
    );
  }

  void _toggleFavorite(
      WidgetRef ref, ProductEntity product, bool isFavorite) {
    final controller =
        ref.read(favoritesProvider.notifier) as FavoritesController;
    if (isFavorite) {
      controller.removeFavorite(product.id);
    } else {
      controller.addFavorite(product);
    }
  }
}

// ── Banner: foto local capturada (pendiente de subir) ─────────────────────
class _CapturedPhotoBanner extends StatelessWidget {
  final CapturedPhotoEntity photo;
  final VoidCallback onClear;
  const _CapturedPhotoBanner(
      {required this.photo, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final sizeKB = (photo.fileSizeBytes / 1024).toStringAsFixed(1);
    final sourceLabel =
        photo.source == PhotoSource.camera ? 'Cámara' : 'Galería';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(
              File(photo.localPath),
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.broken_image, size: 56),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Foto lista para usar',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, color: Colors.green),
                ),
                Text(
                  '$sourceLabel · $sizeKB KB',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                if (!photo.isWithinSizeLimit)
                  const Text(
                    '⚠ Supera 5 MB',
                    style: TextStyle(fontSize: 12, color: Colors.red),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            onPressed: onClear,
            tooltip: 'Quitar foto',
          ),
        ],
      ),
    );
  }
}

// ── Banner: foto subida a Firebase Storage ────────────────────────────────
class _UploadedPhotoBanner extends StatelessWidget {
  final String url;
  final VoidCallback onClear;
  const _UploadedPhotoBanner({required this.url, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.indigo.shade200),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: url,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              placeholder: (_, __) => const SizedBox(
                width: 56,
                height: 56,
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              errorWidget: (_, __, ___) =>
                  const Icon(Icons.broken_image, size: 56),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Foto guardada en la nube',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, color: Colors.indigo),
                ),
                Text(
                  url.length > 40 ? '${url.substring(0, 40)}…' : url,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            onPressed: onClear,
            tooltip: 'Quitar foto',
          ),
        ],
      ),
    );
  }
}

// ── Widgets auxiliares ────────────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.brown),
          const SizedBox(width: 8),
          Text('$label: ',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
