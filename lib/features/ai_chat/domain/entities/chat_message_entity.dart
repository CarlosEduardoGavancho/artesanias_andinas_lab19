// ============================================================================
//  features/ai_chat/domain/entities/chat_message_entity.dart  (Lab 19)
//
//  Entidad pura del Domain. Representa un mensaje del chat sin conocer
//  Gemini ni Firebase. Contiene las reglas de negocio del asistente.
// ============================================================================

import 'package:equatable/equatable.dart';

enum MessageRole { user, model }

class ChatMessageEntity extends Equatable {
  final String id;
  final String text;
  final MessageRole role;
  final DateTime timestamp;
  final bool isStreaming; // true mientras el modelo genera tokens
  final String? productId; // contexto: producto sobre el que se consulta

  const ChatMessageEntity({
    required this.id,
    required this.text,
    required this.role,
    required this.timestamp,
    this.isStreaming = false,
    this.productId,
  });

  // Regla de negocio: ¿el mensaje es del asistente IA?
  bool get isFromModel => role == MessageRole.model;

  // Regla de negocio: mensaje vacío no debe enviarse
  bool get isNotEmpty => text.trim().isNotEmpty;

  // Crear copia para actualizar el texto durante el streaming
  ChatMessageEntity copyWith({String? text, bool? isStreaming}) =>
      ChatMessageEntity(
        id: id,
        text: text ?? this.text,
        role: role,
        timestamp: timestamp,
        isStreaming: isStreaming ?? this.isStreaming,
        productId: productId,
      );

  @override
  List<Object?> get props =>
      [id, text, role, timestamp, isStreaming, productId];
}
