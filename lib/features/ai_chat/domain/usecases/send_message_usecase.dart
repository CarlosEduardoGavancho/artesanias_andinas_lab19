// ============================================================================
//  features/ai_chat/domain/usecases/send_message_usecase.dart  (Lab 19)
//
//  Dos use cases:
//    • SendMessageStreamingUseCase — devuelve Stream de tokens (UI principal)
//    • SendMessageUseCase          — devuelve respuesta completa (tests/fallback)
// ============================================================================

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/chat_message_entity.dart';
import '../repositories/ai_chat_repository.dart';

/// Parámetros tipados para los use cases de envío
class SendMessageParams {
  final String message;
  final String? productContext;

  const SendMessageParams({required this.message, this.productContext});
}

/// Use case para streaming (devuelve Stream, no Future)
class SendMessageStreamingUseCase {
  final AiChatRepository repository;

  const SendMessageStreamingUseCase(this.repository);

  Stream<Either<Failure, String>> call(SendMessageParams params) =>
      repository.sendMessageStreaming(
        message: params.message,
        productContext: params.productContext,
      );
}

/// Use case para respuesta completa (sin streaming)
class SendMessageUseCase {
  final AiChatRepository repository;

  const SendMessageUseCase(this.repository);

  Future<Either<Failure, ChatMessageEntity>> call(
          SendMessageParams params) =>
      repository.sendMessage(
        message: params.message,
        productContext: params.productContext,
      );
}
