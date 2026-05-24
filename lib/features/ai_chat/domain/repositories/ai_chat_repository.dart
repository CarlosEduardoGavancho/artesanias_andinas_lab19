// ============================================================================
//  features/ai_chat/domain/repositories/ai_chat_repository.dart  (Lab 19)
//
//  Contrato abstracto del repositorio de chat IA.
//  Define el protocolo sin depender de Gemini, Firebase ni Flutter.
// ============================================================================

import 'package:dartz/dartz.dart';
import '../entities/chat_message_entity.dart';
import '../../../../core/errors/failures.dart';

abstract class AiChatRepository {
  // Enviar un mensaje y recibir respuesta completa (sin streaming)
  Future<Either<Failure, ChatMessageEntity>> sendMessage({
    required String message,
    String? productContext,
  });

  // Enviar mensaje con streaming — emite tokens parciales
  Stream<Either<Failure, String>> sendMessageStreaming({
    required String message,
    String? productContext,
  });

  // Recuperar historial de conversación de Firestore
  Future<Either<Failure, List<ChatMessageEntity>>> getChatHistory(
    String userId,
  );

  // Guardar un mensaje en Firestore
  Future<Either<Failure, Unit>> saveMessage({
    required String userId,
    required ChatMessageEntity message,
  });

  // Reiniciar la sesión del chat (nueva conversación)
  void resetSession();

  // Tokens acumulados en la sesión actual (Extensión — contador de tokens)
  int getSessionTokens();
}
