// ============================================================================
//  features/ai_chat/data/datasources/gemini_datasource.dart  (Lab 19)
//
//  Única clase que importa google_generative_ai.
//  Implementa el System Prompt "Tupac", la ChatSession y el streaming.
//
//  Obtén tu API Key GRATUITA en:  https://aistudio.google.com/app/apikey
//
//  POLÍTICA DE CUOTA:
//    Una sola llamada HTTP por invocación del usuario.
//    NO se reintentan los errores 429 — cada reintento automático
//    consume cuota adicional y agrava el rate-limit.
//
//  CONTADOR DE TOKENS (Extensión):
//    _sessionTokens acumula el totalTokenCount de usageMetadata de cada
//    respuesta de Gemini. Se expone a través del getter sessionTokens y
//    se reinicia cuando se llama a resetSession().
// ============================================================================

import 'package:google_generative_ai/google_generative_ai.dart';

// ── PEGA AQUÍ TU API KEY DE GOOGLE AI STUDIO ─────────────────────────────
const _apiKey = 'AIzaSyBoHiLESqRifJKjL1xGRznA-VGBSXQ0L5s';

/// Mensaje amigable que ve el usuario ante un error de cuota.
const _rateLimitMessage =
    'Asistente ocupado. Por favor espera unos segundos antes de volver a preguntar.';

// ── System Prompt del asistente "Tupac" ──────────────────────────────────
const _systemPrompt = '''
Eres "Tupac", el asistente de IA de Artesanías Andinas, una app que
conecta artesanos cusqueños con compradores de todo el mundo.

TU ESPECIALIDAD:
- Experto en artesanías andinas: cerámica, textiles, joyería, retablos,
  mates burilados, tallado en piedra, orfebrería y más.
- Conoces las técnicas tradicionales del Cusco, Puno y Ayacucho.
- Puedes ayudar a compradores a elegir regalos según presupuesto y gusto.
- Puedes explicar el valor cultural detrás de cada pieza artesanal.

TUS REGLAS:
- Responde siempre en el idioma del usuario (español o inglés).
- Máximo 3 párrafos por respuesta; más detalle solo si se pide.
- No inventes precios exactos; usa rangos aproximados.
- Si no sabes algo, dilo con honestidad.
- Nunca te salgas del tema de artesanías andinas y cultura cusqueña.
- Tono: amigable, culto y respetuoso de la cosmovisión andina.
''';

abstract class GeminiDataSource {
  Stream<String> sendMessageStreaming({
    required String message,
    String? productContext,
  });

  Future<String> sendMessage({
    required String message,
    String? productContext,
  });

  void resetSession();

  /// Tokens acumulados en la sesión actual (suma de totalTokenCount de Gemini).
  int get sessionTokens;
}

class GeminiDataSourceImpl implements GeminiDataSource {
  late final GenerativeModel _model;
  late ChatSession _chat;

  /// Acumula los tokens de todas las respuestas desde el inicio o último reset.
  int _sessionTokens = 0;

  @override
  int get sessionTokens => _sessionTokens;

  GeminiDataSourceImpl() {
    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: _apiKey,
      systemInstruction: Content.system(_systemPrompt),
      generationConfig: GenerationConfig(
        temperature: 0.7,
        topK: 40,
        topP: 0.95,
        maxOutputTokens: 1024,
      ),
    );
    _chat = _model.startChat();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  static bool _isRateLimitError(Object e) {
    final msg = e.toString().toLowerCase();
    return msg.contains('429') ||
        msg.contains('resource_exhausted') ||
        msg.contains('quota') ||
        msg.contains('rate_limit') ||
        msg.contains('too many requests');
  }

  // ── Streaming: UNA sola llamada HTTP, acumula tokens del último chunk ─────
  @override
  Stream<String> sendMessageStreaming({
    required String message,
    String? productContext,
  }) async* {
    final fullMessage = productContext != null
        ? 'Contexto: $productContext\n\nPregunta: $message'
        : message;

    try {
      GenerateContentResponse? lastChunk;
      final responseStream =
          _chat.sendMessageStream(Content.text(fullMessage));

      await for (final chunk in responseStream) {
        lastChunk = chunk;
        final text = chunk.text;
        if (text != null && text.isNotEmpty) yield text;
      }

      // Acumular tokens tras recibir la respuesta completa
      _sessionTokens += lastChunk?.usageMetadata?.totalTokenCount ?? 0;
    } catch (e) {
      throw Exception(
        _isRateLimitError(e)
            ? _rateLimitMessage
            : 'Lo siento, ocurrió un error al conectar con el asistente.',
      );
    }
  }

  // ── Respuesta completa: UNA sola llamada HTTP, acumula tokens ─────────────
  @override
  Future<String> sendMessage({
    required String message,
    String? productContext,
  }) async {
    final fullMessage = productContext != null
        ? 'Contexto: $productContext\n\nPregunta: $message'
        : message;

    try {
      final response = await _chat.sendMessage(Content.text(fullMessage));
      _sessionTokens += response.usageMetadata?.totalTokenCount ?? 0;
      return response.text ?? '';
    } catch (e) {
      throw Exception(
        _isRateLimitError(e)
            ? _rateLimitMessage
            : 'Lo siento, ocurrió un error al conectar con el asistente.',
      );
    }
  }

  // ── Reiniciar conversación: nueva ChatSession + resetear contador ──────────
  @override
  void resetSession() {
    _chat = _model.startChat();
    _sessionTokens = 0;
  }
}
