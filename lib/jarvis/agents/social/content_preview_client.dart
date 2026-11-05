import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:funet/core/network/funet_api_endpoints.dart';

/// Contexte publication pour Aperçu IA (référence + champs publics).
class PublicationContentContext {
  const PublicationContentContext({
    required this.publicationId,
    required this.contentType,
    required this.caption,
    required this.authorName,
    this.authorId = '',
    this.mediaUrl,
    this.topicTitle,
    this.recommendationReason,
    this.source,
    this.language = 'FR',
  });

  final String publicationId;
  final String contentType;
  final String caption;
  final String authorName;
  final String authorId;
  final String? mediaUrl;
  final String? topicTitle;
  final String? recommendationReason;
  final String? source;
  final String language;

  Map<String, dynamic> toJson() => {
        'publication_id': publicationId,
        'content_type': contentType,
        'caption': caption,
        'author_name': authorName,
        'author_id': authorId,
        'media_url': mediaUrl,
        'topic_title': topicTitle,
        'recommendation_reason': recommendationReason,
        'source': source,
        'language': language,
      };
}

class ContentPreviewResult {
  const ContentPreviewResult({
    required this.summary,
    required this.contentUnderstanding,
    required this.authorContext,
    required this.sourceContext,
    required this.detectedElements,
    required this.uncertainty,
    required this.suggestedQuestions,
    required this.conversationContextId,
    this.error,
  });

  final String summary;
  final String contentUnderstanding;
  final String authorContext;
  final String sourceContext;
  final List<String> detectedElements;
  final List<String> uncertainty;
  final List<String> suggestedQuestions;
  final String conversationContextId;
  final String? error;

  bool get hasError => error != null;

  factory ContentPreviewResult.fromJson(Map<String, dynamic> json) {
    return ContentPreviewResult(
      summary: (json['summary'] as String?) ?? '',
      contentUnderstanding: (json['content_understanding'] as String?) ?? '',
      authorContext: (json['author_context'] as String?) ?? '',
      sourceContext: (json['source_context'] as String?) ?? 'Origine non déterminée',
      detectedElements: (json['detected_elements'] as List?)
              ?.map((e) => '$e')
              .toList() ??
          const [],
      uncertainty:
          (json['uncertainty'] as List?)?.map((e) => '$e').toList() ?? const [],
      suggestedQuestions: (json['suggested_questions'] as List?)
              ?.map((e) => '$e')
              .toList() ??
          const [],
      conversationContextId:
          (json['conversation_context_id'] as String?) ?? '',
    );
  }

  factory ContentPreviewResult.unavailable() => const ContentPreviewResult(
        summary: '',
        contentUnderstanding: '',
        authorContext: '',
        sourceContext: '',
        detectedElements: [],
        uncertainty: [],
        suggestedQuestions: [],
        conversationContextId: '',
        error: 'L\'Aperçu IA est momentanément indisponible.',
      );
}

/// Façade FUNET — appelle JARVIS Core `/content_preview/*`,
/// avec analyse locale de secours (mêmes règles, pas de second cerveau).
class ContentPreviewClient {
  const ContentPreviewClient({this.baseUrl, this.httpClient});

  final String? baseUrl;
  final http.Client? httpClient;

  String get _base => baseUrl ?? FunetApiEndpoints.jarvisBaseUrl;

  Future<ContentPreviewResult> analyze(PublicationContentContext ctx) async {
    try {
      final raw = await _post('/content_preview/analyze', ctx.toJson());
      if (raw == null) return _localAnalyze(ctx);
      if (raw['error'] != null) return ContentPreviewResult.unavailable();
      return ContentPreviewResult.fromJson(raw);
    } catch (_) {
      return _localAnalyze(ctx);
    }
  }

  Future<String> followUp({
    required String conversationContextId,
    required String question,
  }) async {
    try {
      final raw = await _post('/content_preview/follow_up', {
        'conversation_context_id': conversationContextId,
        'question': question,
      });
      if (raw == null) {
        return _localFollowUp(conversationContextId, question);
      }
      return (raw['answer'] as String?) ??
          'Je n\'ai pas pu répondre pour le moment.';
    } catch (_) {
      return _localFollowUp(conversationContextId, question);
    }
  }

  Future<Map<String, dynamic>?> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final client = httpClient ?? http.Client();
    final owned = httpClient == null;
    try {
      final response = await client
          .post(
            Uri.parse('$_base$path'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
      return null;
    } catch (_) {
      return null;
    } finally {
      if (owned) client.close();
    }
  }

  /// Secours offline — mêmes règles que JARVIS Core ContentPreviewEngine.
  ContentPreviewResult _localAnalyze(PublicationContentContext ctx) {
    final caption = ctx.caption.trim();
    final typeLabel = switch (ctx.contentType) {
      'photo' => 'une photo',
      'video' => 'une vidéo',
      'live' => 'un live',
      'fuwrite' => 'un FuTexte',
      'account' => 'une publication de compte',
      _ => 'une publication',
    };
    final uncertainty = <String>[];
    final elements = <String>[];

    final String summary;
    var understanding = '';
    if (caption.isNotEmpty) {
      summary =
          'Cette publication montre $typeLabel accompagné(e) du message : « $caption ».';
      understanding =
          'Le sujet principal semble être lié à « $caption ». Le type de contenu déclaré est ${ctx.contentType}.';
      elements.add('Légende / texte : $caption');
    } else {
      summary =
          'Cette publication présente $typeLabel sans légende textuelle fournie.';
      understanding =
          'Le sujet textuel n\'est pas disponible dans les métadonnées.';
      uncertainty.add('Aucune légende n\'est disponible — le résumé textuel reste limité.');
    }

    if (ctx.topicTitle != null && ctx.topicTitle!.trim().isNotEmpty) {
      elements.add('Tendance associée : ${ctx.topicTitle}');
      understanding += ' Elle apparaît dans la tendance « ${ctx.topicTitle} ».';
    }
    if (ctx.recommendationReason != null) {
      elements.add('Raison affichée : ${ctx.recommendationReason}');
    }
    if (ctx.mediaUrl != null && ctx.mediaUrl!.isNotEmpty) {
      elements.add('Média associé présent (URL fournie).');
      if (['photo', 'video', 'live'].contains(ctx.contentType)) {
        uncertainty.add(
          'Aucune analyse visuelle pixel par pixel n\'a été exécutée ici — '
          'seules les métadonnées et le texte fournis sont utilisés.',
        );
      }
    }

    final author = ctx.authorName.trim().isEmpty ? 'Auteur inconnu' : ctx.authorName;
    final authorContext =
        'Auteur affiché : $author${ctx.authorId.isNotEmpty ? ' (@${ctx.authorId})' : ''}. '
        'Informations limitées au profil public fourni par la publication.';

    final source = (ctx.source ?? '').trim();
    final sourceContext = source.isEmpty
        ? 'Origine non déterminée'
        : 'Source déclarée : $source';
    if (source.isEmpty) {
      uncertainty.add(
        'L\'origine / la source externe n\'est pas clairement identifiable '
        'dans les données de la publication.',
      );
    }

    final convId = 'local-${ctx.publicationId}-${DateTime.now().millisecondsSinceEpoch}';
    _localSessions[convId] = _LocalSession(ctx: ctx, resultSummary: summary, understanding: understanding, authorContext: authorContext, sourceContext: sourceContext, elements: elements, uncertainty: uncertainty);

    return ContentPreviewResult(
      summary: summary,
      contentUnderstanding: understanding,
      authorContext: authorContext,
      sourceContext: sourceContext,
      detectedElements: elements,
      uncertainty: uncertainty,
      suggestedQuestions: const [
        'Peux-tu m\'expliquer cette publication ?',
        'Donne-moi plus de contexte',
        'Qu\'est-ce qui est important ici ?',
        'Qui est l\'auteur ?',
        'Quelle est l\'origine de cette information ?',
      ],
      conversationContextId: convId,
    );
  }

  String _localFollowUp(String conversationId, String question) {
    final session = _localSessions[conversationId];
    if (session == null) {
      return 'Je n\'ai plus le contexte de cette publication. Rouvre l\'Aperçu IA pour continuer.';
    }
    final q = question.trim().toLowerCase();
    if (q.contains('auteur') || q.contains('personne') || q.contains('qui')) {
      return '${session.authorContext} Je ne dispose pas d\'autres informations privées sur cette personne.';
    }
    if (q.contains('origine') || q.contains('source')) {
      if (session.sourceContext.startsWith('Source')) return '${session.sourceContext}.';
      return 'L\'origine n\'est pas clairement identifiable dans cette publication. Je ne peux pas inventer une source.';
    }
    if (q.contains('important') || q.contains('élément')) {
      if (session.elements.isEmpty) return 'Aucun élément important supplémentaire n\'est disponible.';
      return 'Éléments importants disponibles :\n${session.elements.map((e) => '• $e').join('\n')}';
    }
    return '${session.resultSummary} ${session.understanding}';
  }
}

class _LocalSession {
  _LocalSession({
    required this.ctx,
    required this.resultSummary,
    required this.understanding,
    required this.authorContext,
    required this.sourceContext,
    required this.elements,
    required this.uncertainty,
  });

  final PublicationContentContext ctx;
  final String resultSummary;
  final String understanding;
  final String authorContext;
  final String sourceContext;
  final List<String> elements;
  final List<String> uncertainty;
}

final Map<String, _LocalSession> _localSessions = {};
