// ============================================================================
//  core/services/encryption_service.dart  (Lab 12)
//
//  Cifra y descifra datos sensibles con AES-256-CBC.
//  La clave se deriva de la frase secreta mediante SHA-256.
//  El IV se deriva de la clave mediante MD5 para que sea determinista
//  (misma clave → mismo IV → descifrado consistente).
// ============================================================================

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;

class EncryptionService {
  late final enc.Key _key;
  late final enc.IV _iv;

  EncryptionService({String? secretKey}) {
    final phrase = secretKey ?? 'artesanias_andinas_secure_key_2024';

    // Clave de 32 bytes (AES-256) derivada con SHA-256
    final keyBytes = sha256.convert(utf8.encode(phrase)).bytes;
    _key = enc.Key(Uint8List.fromList(keyBytes));

    // IV de 16 bytes derivado con MD5 (determinista para permitir descifrado)
    final ivBytes = md5.convert(utf8.encode(phrase)).bytes;
    _iv = enc.IV(Uint8List.fromList(ivBytes));
  }

  // ── Cifrado ───────────────────────────────────────────────────────────────

  String encrypt(String plainText) {
    final encrypter = enc.Encrypter(enc.AES(_key, mode: enc.AESMode.cbc));
    return encrypter.encrypt(plainText, iv: _iv).base64;
  }

  // ── Descifrado ────────────────────────────────────────────────────────────

  String decrypt(String encryptedBase64) {
    final encrypter = enc.Encrypter(enc.AES(_key, mode: enc.AESMode.cbc));
    return encrypter.decrypt64(encryptedBase64, iv: _iv);
  }

  // ── Hash unidireccional (para comparar sin exponer el original) ───────────

  String hashData(String data) =>
      sha256.convert(utf8.encode(data)).toString();

  // ── Verificación de integridad ────────────────────────────────────────────

  bool verifyHash(String data, String hash) => hashData(data) == hash;
}
