// ============================================================================
//  features/ai_chat/data/models/chat_message_model.dart  (Lab 19)
//
//  DTO que extiende ChatMessageEntity con conversión a/desde Firestore.
//  También tiene factory para crear un mensaje de streaming parcial.
// ============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/chat_message_entity.dart';

class ChatMessageModel extends ChatMessageEntity {
  const ChatMessageModel({
    required super.id,
    required super.text,
    required super.role,
    required super.timestamp,
    super.isStreaming,
    super.productId,
  });

  // ── Desde Firestore → ChatMessageModel ────────────────────────────────
  factory ChatMessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatMessageModel(
      id: doc.id,
      text: data['text'] as String,
      role: (data['role'] as String) == 'user'
          ? MessageRole.user
          : MessageRole.model,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      productId: data['productId'] as String?,
    );
  }

  // ── ChatMessageModel → Firestore ──────────────────────────────────────
  Map<String, dynamic> toFirestore() => {
        'text': text,
        'role': role == MessageRole.user ? 'user' : 'model',
        'timestamp': Timestamp.fromDate(timestamp),
        if (productId != null) 'productId': productId,
      };

  // ── Desde token de streaming parcial ─────────────────────────────────
  factory ChatMessageModel.streaming(String partialText) => ChatMessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: partialText,
        role: MessageRole.model,
        timestamp: DateTime.now(),
        isStreaming: true,
      );

  // ── Desde entidad genérica (para guardar en Firestore) ────────────────
  factory ChatMessageModel.fromEntity(ChatMessageEntity entity) =>
      ChatMessageModel(
        id: entity.id,
        text: entity.text,
        role: entity.role,
        timestamp: entity.timestamp,
        isStreaming: entity.isStreaming,
        productId: entity.productId,
      );
}
