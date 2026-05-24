// ============================================================================
//  features/camera/presentation/widgets/photo_preview_card.dart  (Lab 18)
//
//  Widget que muestra la foto capturada con sus metadatos y advertencias.
// ============================================================================

import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/entities/captured_photo_entity.dart';

class PhotoPreviewCard extends StatelessWidget {
  final CapturedPhotoEntity photo;
  const PhotoPreviewCard({super.key, required this.photo});

  @override
  Widget build(BuildContext context) {
    final sizeKB = (photo.fileSizeBytes / 1024).toStringAsFixed(1);
    return Column(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(photo.localPath),
              fit: BoxFit.cover,
              width: double.infinity,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            Chip(
              label: Text('$sizeKB KB'),
              backgroundColor: photo.isWithinSizeLimit
                  ? Colors.green.shade50
                  : Colors.red.shade50,
            ),
            Chip(
              label: Text(
                photo.source == PhotoSource.camera ? 'Cámara' : 'Galería',
              ),
            ),
            if (!photo.isWithinSizeLimit)
              const Chip(
                label: Text('⚠ Muy grande'),
                backgroundColor: Color(0xFFFFE0E0),
              ),
          ],
        ),
      ],
    );
  }
}
