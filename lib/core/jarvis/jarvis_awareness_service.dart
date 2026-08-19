import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';

/// Context-aware local Jarvis replies — always consults [ContextEngine] first.
abstract final class JarvisAwarenessService {
  static JarvisCommandResponse? tryAnswer(
    String text, {
    Map<String, dynamic>? pendingProposal,
  }) {
    final n = _normalize(text);
    final ctx = ContextEngine.instance.getCurrentContext();

    if (_isConfirmation(n) && pendingProposal != null) {
      return JarvisCommandResponse(
        success: true,
        action: pendingProposal['confirm_action'] as String? ??
            JarvisActions.openContent,
        message: pendingProposal['confirm_message'] as String? ??
            'Très bien, je l\'ouvre.',
        payload: Map<String, dynamic>.from(
          pendingProposal['payload'] as Map? ?? {},
        ),
      );
    }

    if (_isRejection(n)) {
      return const JarvisCommandResponse(
        success: true,
        action: JarvisActions.conversation,
        message: 'Très bien, je n\'exécute rien.',
        payload: {},
      );
    }

    final send = _tryParseSendMessage(n, text);
    if (send != null) return send;

    if (_asksWhereAmI(n)) {
      return JarvisCommandResponse(
        success: true,
        action: JarvisActions.conversation,
        message: ContextEngine.instance.locationDescription(),
        payload: {},
      );
    }

    if (_asksWhoSentMessage(n)) {
      final senders =
          (ctx['unread_message_senders'] as List?)?.cast<String>() ?? [];
      if (senders.isEmpty) {
        return const JarvisCommandResponse(
          success: true,
          action: JarvisActions.conversation,
          message: 'Tu n\'as pas de nouveau message non lu pour le moment.',
          payload: {},
        );
      }
      if (senders.length == 1) {
        return JarvisCommandResponse(
          success: true,
          action: JarvisActions.conversation,
          message: '${senders.first} vient de t\'envoyer un message.',
          payload: {},
        );
      }
      return JarvisCommandResponse(
        success: true,
        action: JarvisActions.conversation,
        message:
            'Tu as des messages de ${senders.take(3).join(', ')}.',
        payload: {},
      );
    }

    if (_asksOpenPopular(n)) {
      return _openContentFromContext(
        ctx['most_popular_content'] as Map<String, dynamic>?,
        label: 'le plus populaire',
        direct: true,
      );
    }

    if (_asksOpenMostLiked(n)) {
      return _openContentFromContext(
        ctx['most_liked_content'] as Map<String, dynamic>?,
        label: 'le plus aimé',
        direct: n.contains('ouvre') || n.contains('ouvrir'),
      );
    }

    if (n.contains('plus aime') || n.contains('plus aimé')) {
      return _openContentFromContext(
        ctx['most_liked_content'] as Map<String, dynamic>?,
        label: 'le plus aimé',
        direct: false,
      );
    }

    if (n.contains('plus populaire') || n.contains('plus vu')) {
      return _openContentFromContext(
        ctx['most_popular_content'] as Map<String, dynamic>?,
        label: 'le plus populaire',
        direct: false,
      );
    }

    if (n.contains('live')) {
      final lives = (ctx['live_streams'] as List?)?.cast<Map>() ?? [];
      if (lives.isEmpty) {
        return const JarvisCommandResponse(
          success: true,
          action: JarvisActions.conversation,
          message: 'Aucun live en cours pour le moment.',
          payload: {},
        );
      }
      final top = Map<String, dynamic>.from(lives.first);
      final title = top['title'] as String? ?? 'un live';
      if (n.contains('ouvre') || n.contains('ouvrir')) {
        return JarvisCommandResponse(
          success: true,
          action: JarvisActions.openLive,
          message: 'J\'ouvre le live $title.',
          payload: {'liveId': top['id']},
        );
      }
      return JarvisCommandResponse(
        success: true,
        action: JarvisActions.proposeOpen,
        message:
            'Le live « $title » est le plus suivi. Veux-tu que je l\'ouvre ?',
        payload: {'liveId': top['id']},
        requiresConfirmation: true,
      );
    }

    if (n.contains('tendance')) {
      final topic = ctx['trending_topic'] as String? ?? 'FUNET';
      return JarvisCommandResponse(
        success: true,
        action: JarvisActions.conversation,
        message: 'La tendance FUNET du moment : $topic.',
        payload: {},
      );
    }

    if (n.contains('notification') || n.contains('alerte')) {
      final notes = (ctx['notifications'] as List?)?.cast<String>() ?? [];
      if (notes.isEmpty) {
        return const JarvisCommandResponse(
          success: true,
          action: JarvisActions.conversation,
          message: 'Aucune alerte importante pour le moment.',
          payload: {},
        );
      }
      return JarvisCommandResponse(
        success: true,
        action: JarvisActions.conversation,
        message: 'Alerte importante : ${notes.first}.',
        payload: {},
      );
    }

    return null;
  }

  static JarvisCommandResponse? _openContentFromContext(
    Map<String, dynamic>? content, {
    required String label,
    required bool direct,
  }) {
    if (content == null || content.isEmpty) {
      return const JarvisCommandResponse(
        success: true,
        action: JarvisActions.conversation,
        message: 'Je n\'ai pas encore de contenu à analyser.',
        payload: {},
      );
    }
    final caption =
        (content['caption'] as String? ?? 'ce contenu').split('\n').first;
    final author = content['author'] as String? ?? 'un créateur';
    final id = content['id'] as String? ?? '';

    if (direct) {
      return JarvisCommandResponse(
        success: true,
        action: JarvisActions.openContent,
        message: 'J\'ouvre le contenu $label : « $caption » de $author.',
        payload: {'contentId': id},
      );
    }

    final metric = label.contains('aimé')
        ? '${content['likes']} likes'
        : '${content['views']} vues';
    return JarvisCommandResponse(
      success: true,
      action: JarvisActions.proposeOpen,
      message:
          'Le contenu $label est « $caption » de $author avec $metric. Veux-tu que je l\'ouvre ?',
      payload: {'contentId': id},
      requiresConfirmation: true,
    );
  }

  static String _normalize(String text) {
    return text.toLowerCase().replaceAll('’', "'").trim();
  }

  static bool _isConfirmation(String n) {
    return n.contains('oui') ||
        n.contains('ouais') ||
        n == 'ok' ||
        n.contains('vas y') ||
        n.contains('d accord');
  }

  static bool _isRejection(String n) {
    return n.contains('non') ||
        n.contains('annule') ||
        n.contains('pas maintenant');
  }

  static bool _asksWhereAmI(String n) {
    return n.contains('ou suis') ||
        n.contains('où suis') ||
        n.contains('quel ecran') ||
        n.contains('quelle page');
  }

  static bool _asksWhoSentMessage(String n) {
    return (n.contains('qui') && n.contains('message')) ||
        n.contains('qui m a envoye') ||
        n.contains("qui m'a envoye") ||
        n.contains("qui m'a envoyé");
  }

  static bool _asksOpenPopular(String n) {
    return (n.contains('ouvre') || n.contains('ouvrir')) &&
        (n.contains('plus populaire') || n.contains('plus vu'));
  }

  static bool _asksOpenMostLiked(String n) {
    return (n.contains('ouvre') || n.contains('ouvrir')) &&
        (n.contains('plus aime') || n.contains('plus aimé'));
  }

  /// « Dis à Billy que… », « écris-lui… », « envoie à X… »
  static JarvisCommandResponse? _tryParseSendMessage(String n, String raw) {
    final explicitSend = RegExp(
      r'\b(dis|dire|ecris|écris|envoie|envoyer|envoie[- ]lui|dis[- ]lui|ecris[- ]lui|écris[- ]lui)\b',
    ).hasMatch(n);
    if (!explicitSend) return null;

    // Pattern: dis/écris/envoie à NAME que/de TEXT
    final named = RegExp(
      r'(?:dis|dire|ecris|écris|envoie|envoyer)\s+(?:a|à|au)?\s*([a-z0-9_.\-]+)\s+(?:que|de|:)\s+(.+)',
      caseSensitive: false,
    ).firstMatch(raw.trim());

    if (named != null) {
      final recipient = named.group(1)!.trim();
      final body = named.group(2)!.trim();
      if (recipient.isNotEmpty && body.isNotEmpty) {
        return JarvisCommandResponse(
          success: true,
          action: JarvisActions.sendMessage,
          message: 'J\'envoie le message à $recipient.',
          payload: {
            'recipient': recipient,
            'text': _normalizeOutboundBody(body),
          },
        );
      }
    }

    // Pattern: dis-lui / écris-lui / envoie-lui que TEXT (conversation ouverte)
    final lui = RegExp(
      r'(?:dis|ecris|écris|envoie)[- ]?(?:lui|elle)\s+(?:que|de|:)?\s*(.+)',
      caseSensitive: false,
    ).firstMatch(raw.trim());
    if (lui != null) {
      final body = lui.group(1)!.trim();
      if (body.isNotEmpty) {
        return JarvisCommandResponse(
          success: true,
          action: JarvisActions.sendMessage,
          message: 'J\'envoie le message.',
          payload: {
            'recipient': 'lui',
            'text': _normalizeOutboundBody(body),
          },
        );
      }
    }

    // Pattern: dis à NAME TEXT (sans « que »)
    final shortNamed = RegExp(
      r'(?:dis|ecris|écris|envoie)\s+(?:a|à)\s+([a-z0-9_.\-]+)\s+(.+)',
      caseSensitive: false,
    ).firstMatch(raw.trim());
    if (shortNamed != null) {
      final recipient = shortNamed.group(1)!.trim();
      final body = shortNamed.group(2)!.trim();
      if (recipient.isNotEmpty &&
          body.isNotEmpty &&
          !RegExp(r'^(que|de)\b', caseSensitive: false).hasMatch(body)) {
        return JarvisCommandResponse(
          success: true,
          action: JarvisActions.sendMessage,
          message: 'J\'envoie le message à $recipient.',
          payload: {
            'recipient': recipient,
            'text': _normalizeOutboundBody(body),
          },
        );
      }
    }

    return null;
  }

  static String _normalizeOutboundBody(String body) {
    var t = body.trim();
    // Retire un « que » initial résiduel.
    t = t.replaceFirst(RegExp(r'^(que|de)\s+', caseSensitive: false), '');
    // Formulation naturelle courte.
    if (t.toLowerCase().startsWith('je viens')) {
      return t;
    }
    return t;
  }
}
