import 'package:flutter/material.dart';
import 'package:funet/core/data/live_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/messaging/funet_outbound_chat_service.dart';
import 'package:funet/core/messaging/send_animation/funet_global_send_animation.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/features/flow/presentation/live_view_page.dart';

abstract final class JarvisActionExecutor {
  static const _sensitiveActions = {
    JarvisActions.createPost,
  };

  /// Phrase TTS après un envoi réussi (lue par le moteur vocal).
  static String? lastSendSpeakMessage;

  static Future<void> execute(
    BuildContext context,
    JarvisCommandResponse response,
  ) async {
    if (!response.success) return;
    lastSendSpeakMessage = null;

    final needsConfirm = response.requiresConfirmation ||
        _sensitiveActions.contains(response.action) ||
        response.action == JarvisActions.proposeOpen;

    if (needsConfirm) {
      final confirmed = await confirmSensitiveAction(context, response);
      if (!confirmed || !context.mounted) return;
    }

    VoicePipelineLog.funetActionExecuted(response.action);

    switch (response.action) {
      case JarvisActions.openHome:
        FunetRootScope.maybeOf(context)?.selectTab(0);
        FunetRootNavigation.goHome();
      case JarvisActions.openFlow:
        FunetRootScope.maybeOf(context)?.selectTab(1);
        FunetRootNavigation.goFlow();
      case JarvisActions.openDiscover:
        FunetRootScope.maybeOf(context)?.selectTab(2);
        FunetRootNavigation.goDiscover();
      case JarvisActions.openChat:
        FunetRootScope.maybeOf(context)?.selectTab(3);
        FunetRootNavigation.goChat();
      case JarvisActions.openFusion:
        FunetRootScope.maybeOf(context)?.selectTab(4);
        FunetRootNavigation.goFusion();
      case JarvisActions.openMe:
        FunetRootScope.maybeOf(context)?.selectTab(5);
        FunetRootNavigation.goMe();
      case JarvisActions.createPost:
        final text = response.payload['text'] as String? ?? '';
        _publishSimpleMessage(context, text);
      case JarvisActions.searchUser:
        final query = response.payload['query'] as String? ?? '';
        FunetInteractions.openSearch(
          context,
          scope: FunetSearchScope.profile,
          hint: 'Rechercher un créateur…',
          initialQuery: query,
        );
      case JarvisActions.openContent:
        final contentId = response.payload['contentId'] as String? ?? '';
        _openContent(context, contentId);
      case JarvisActions.openLive:
        final liveId = response.payload['liveId'] as String? ?? '';
        _openLive(context, liveId);
      case JarvisActions.proposeOpen:
        final contentId = response.payload['contentId'] as String?;
        final liveId = response.payload['liveId'] as String?;
        if (contentId != null && contentId.isNotEmpty) {
          _openContent(context, contentId);
        } else if (liveId != null && liveId.isNotEmpty) {
          _openLive(context, liveId);
        }
      case JarvisActions.sendMessage:
        await _sendChatMessage(context, response);
    }
  }

  /// Envoi réel via [FunetOutboundChatService] → même avion global.
  static Future<void> _sendChatMessage(
    BuildContext context,
    JarvisCommandResponse response,
  ) async {
    final payload = response.payload;
    var recipient = (payload['recipient'] as String? ?? '').trim();
    final text = (payload['text'] as String? ?? '').trim();

    if (text.isEmpty) {
      lastSendSpeakMessage = 'Je n\'ai pas compris le message à envoyer.';
      return;
    }

    // « Dis-lui… » dans une conversation ouverte → destinataire = interlocuteur.
    if (recipient.isEmpty ||
        recipient == 'lui' ||
        recipient == 'elle' ||
        recipient == 'them') {
      final ctx = ContextEngine.instance.getCurrentContext();
      recipient = (ctx['open_conversation_username'] as String? ?? '').trim();
    }

    if (recipient.isEmpty) {
      lastSendSpeakMessage =
          'À qui dois-je envoyer ce message ? Dis-moi le prénom.';
      return;
    }

    final result = await FunetOutboundChatService.instance.sendByRecipientName(
      recipient: recipient,
      text: text,
      context: context,
      animationOrigin: FunetGlobalSendAnimationController
          .instance.registeredComposerOrigin,
      requestId: payload['requestId'] as String?,
    );

    if (!context.mounted) return;

    if (result.duplicate) {
      lastSendSpeakMessage = 'Message déjà envoyé.';
      return;
    }

    if (!result.ok) {
      lastSendSpeakMessage = result.errorLabel == 'Destinataire introuvable'
          ? 'Je ne trouve pas $recipient dans tes contacts.'
          : (result.errorLabel ?? 'Échec de l\'envoi.');
      return;
    }

    final name = result.peer.displayName.split(RegExp(r'[\s.]+')).first;
    lastSendSpeakMessage = 'Message envoyé à $name.';
  }

  /// Aperçu / confirmation avant action sensible (publication, ouverture…).
  static Future<bool> confirmSensitiveAction(
    BuildContext context,
    JarvisCommandResponse response,
  ) async {
    if (response.action == JarvisActions.createPost) {
      final text = (response.payload['text'] as String? ?? '').trim();
      final choice = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Voici la publication préparée :'),
          content: Text(text.isEmpty ? '(texte vide)' : text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'cancel'),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'edit'),
              child: const Text('Modifier'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'publish'),
              child: const Text('Publier'),
            ),
          ],
        ),
      );
      return choice == 'publish';
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer l’action'),
        content: Text(
          response.message.isNotEmpty
              ? response.message
              : 'Jarvis a préparé une action. Continuer ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
    return ok == true;
  }

  static void _publishSimpleMessage(BuildContext context, String text) {
    if (text.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Message publié sur FUNET : $text'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static void _openContent(BuildContext context, String contentId) {
    String caption = 'ce contenu';
    for (final publication in MockData.publications) {
      if (publication.id == contentId) {
        caption = publication.caption.split('\n').first;
        break;
      }
    }
    FunetRootScope.maybeOf(context)?.selectTab(0);
    FunetRootNavigation.goHome();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ouverture du contenu : $caption'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static void _openLive(BuildContext context, String liveId) {
    for (final stream in LiveMockData.liveStreams) {
      if (stream.id == liveId) {
        LiveViewPage.open(context, stream);
        return;
      }
    }
    FunetRootScope.maybeOf(context)?.selectTab(1);
    FunetRootNavigation.goFlow();
  }
}
