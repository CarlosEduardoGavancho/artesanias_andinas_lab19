// ============================================================================
//  features/camera/presentation/pages/camera_page.dart  (Lab 18 + Extensión)
//
//  Pantalla de captura de fotos para el catálogo de Artesanías Andinas.
//
//  Extensión: recibe [productId] y [initialSource] opcionales.
//    • Si initialSource != null → dispara la cámara / galería en initState.
//    • Si productId != null → muestra botón "Subir foto a la nube" y
//      navega de vuelta con la URL cuando la subida finaliza.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../controllers/camera_controller.dart';
import '../widgets/photo_preview_card.dart';

class CameraPage extends ConsumerStatefulWidget {
  /// ID del producto al que se asocia la foto (puede ser null si se usa
  /// la página sin contexto de producto).
  final String? productId;

  /// 'camera' | 'gallery' — si no es null, la página dispara la acción
  /// automáticamente en initState.
  final String? initialSource;

  const CameraPage({super.key, this.productId, this.initialSource});

  @override
  ConsumerState<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends ConsumerState<CameraPage> {
  @override
  void initState() {
    super.initState();
    // Disparar captura automática si se indicó una fuente inicial
    if (widget.initialSource != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.initialSource == 'gallery') {
          ref.read(cameraProvider.notifier).pickFromGallery();
        } else {
          ref.read(cameraProvider.notifier).takePhoto();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cameraState = ref.watch(cameraProvider);

    // Escuchar errores → SnackBar
    ref.listen<CameraState>(cameraProvider, (prev, next) {
      if (next.status == CameraStatus.error) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(next.errorMessage ?? 'Error de cámara'),
          backgroundColor: Colors.red,
        ));
      }

      // Subida completada → volver con la URL
      if (next.status == CameraStatus.uploaded &&
          next.uploadedUrl != null &&
          widget.productId != null) {
        context.pop(next.uploadedUrl);
      }
    });

    final isBusy = cameraState.status == CameraStatus.capturing ||
        cameraState.status == CameraStatus.uploading;

    return Scaffold(
      appBar: AppBar(title: const Text('Foto para Artesanía')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Vista previa de la foto capturada
            Expanded(
              child: cameraState.photo != null
                  ? PhotoPreviewCard(photo: cameraState.photo!)
                  : _EmptyPhotoPlaceholder(isLoading: isBusy),
            ),
            const SizedBox(height: 16),

            // Botón: Tomar foto con cámara
            ElevatedButton.icon(
              onPressed: isBusy
                  ? null
                  : () => ref.read(cameraProvider.notifier).takePhoto(),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Tomar foto'),
              style:
                  ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            ),
            const SizedBox(height: 8),

            // Botón: Seleccionar de galería
            OutlinedButton.icon(
              onPressed: isBusy
                  ? null
                  : () => ref.read(cameraProvider.notifier).pickFromGallery(),
              icon: const Icon(Icons.photo_library),
              label: const Text('Seleccionar de galería'),
            ),

            if (cameraState.photo != null) ...[
              const SizedBox(height: 8),

              // ── Extensión: botón Subir a la nube ───────────────────────
              if (widget.productId != null)
                FilledButton.icon(
                  onPressed: cameraState.status == CameraStatus.uploading
                      ? null
                      : () => ref
                          .read(cameraProvider.notifier)
                          .uploadPhoto(widget.productId!),
                  icon: cameraState.status == CameraStatus.uploading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.cloud_upload),
                  label: Text(
                    cameraState.status == CameraStatus.uploading
                        ? 'Subiendo…'
                        : 'Subir foto a la nube',
                  ),
                  style: FilledButton.styleFrom(
                      backgroundColor: Colors.indigo),
                )
              // Si no hay productId: botón clásico "Usar esta foto"
              else
                FilledButton.icon(
                  onPressed: () =>
                      context.pop(cameraState.photo),
                  icon: const Icon(Icons.check),
                  label: const Text('Usar esta foto'),
                  style: FilledButton.styleFrom(
                      backgroundColor: Colors.green),
                ),

              TextButton(
                onPressed: isBusy
                    ? null
                    : () => ref.read(cameraProvider.notifier).reset(),
                child: const Text('Volver a intentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyPhotoPlaceholder extends StatelessWidget {
  final bool isLoading;
  const _EmptyPhotoPlaceholder({required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 2),
      ),
      child: Center(
        child: isLoading
            ? const CircularProgressIndicator()
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo,
                      size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  const Text(
                    'Captura o selecciona una foto',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
      ),
    );
  }
}
