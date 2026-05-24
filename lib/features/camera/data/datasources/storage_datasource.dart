// ============================================================================
//  features/camera/data/datasources/storage_datasource.dart  (Extensión)
//
//  Única clase que importa firebase_storage.
//  Sube archivos al bucket usando la ruta:  products/{productId}/{timestamp}.jpg
// ============================================================================

import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

abstract class StorageDataSource {
  Future<String> uploadPhoto(String localPath, String productId);
}

class StorageDataSourceImpl implements StorageDataSource {
  final FirebaseStorage _storage;

  StorageDataSourceImpl(this._storage);

  @override
  Future<String> uploadPhoto(String localPath, String productId) async {
    final file = File(localPath);
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';

    // Ruta en Storage: products/42/1716500123456.jpg
    final ref = _storage.ref('products/$productId/$fileName');

    // Sube el archivo y espera a que termine
    final snapshot = await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    // Obtiene la URL pública de descarga
    final downloadUrl = await snapshot.ref.getDownloadURL();
    return downloadUrl;
  }
}
