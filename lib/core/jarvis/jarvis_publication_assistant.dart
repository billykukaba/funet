import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/jarvis/jarvis_publication_insight_store.dart';
import 'package:funet/core/publications/funet_publication_kind.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/voice/background_voice_service.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

/// Explique une publication via JARVIS (Core si dispo, sinon host intelligent).
abstract final class JarvisPublicationAssistant {
  static const _importanceAsk =
      'Est-ce que cette information est importante pour toi ?';

  static Future<void> explain(
    BuildContext context,
    FunetPublicationContext publication,
  ) async {
    ContextEngine.instance.updateContext(
      openPublicationId: publication.publicationId,
      openPublicationCaption: publication.content,
    );

    var message = await _resolveExplanation(publication);
    if (!_mentionsImportance(message)) {
      message = '$message $_importanceAsk';
    }

    JarvisPublicationInsightStore.instance.setPendingImportance(publication);
    VoicePipelineLog.jarvisApiResponse('explain_publication', message);

    try {
      await BackgroundVoiceService.instance.textToSpeech.speakAndWait(message);
    } catch (e) {
      VoicePipelineLog.jarvisError('publication explain TTS: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 6),
          ),
        );
      }
    }
  }

  static Future<String> _resolveExplanation(
    FunetPublicationContext publication,
  ) async {
    try {
      final client = JarvisClient();
      final userId = FunetCurrentUserStore.instance.user.id;
      final response = await client
          .sendTurn(
            userId: userId,
            text:
                'Explique naturellement cette publication FUNET à l’utilisateur, '
                'puis demande si l’information est importante pour lui.',
            context: {
              ...ContextEngine.instance.getCurrentContext(),
              'intent': 'explain_publication',
              'publication': publication.toJson(),
            },
            source: 'funet_publication_jarvis',
          )
          .timeout(const Duration(seconds: 8));
      final msg = response.message.trim();
      if (msg.isNotEmpty && response.success) return msg;
    } catch (e) {
      VoicePipelineLog.jarvisError('publication explain core: $e');
    }
    return _localExplain(publication);
  }

  static bool _mentionsImportance(String message) {
    final n = message.toLowerCase();
    return n.contains('important') ||
        n.contains('prioritaire') ||
        n.contains('utile pour toi');
  }

  /// Explication host — compréhensive, pas une lecture brute.
  static String _localExplain(FunetPublicationContext p) {
    final author = p.author.trim().isEmpty ? 'un créateur FUNET' : p.author;
    final body = p.content.trim();
    final short = body.length > 160 ? '${body.substring(0, 157)}…' : body;

    final core = switch (p.kind) {
      FunetPublicationKind.futext => body.isEmpty
          ? 'Cette Futext de $author partage une réflexion courte sur FUNET.'
          : 'Cette Futext de $author développe l’idée suivante : « $short ». '
              'Le point principal est le message textuel lui-même — '
              'une prise de position ou une pensée à retenir.',
      FunetPublicationKind.photo =>
        'Cette photo publiée par $author${short.isEmpty ? '' : ' — « $short »'}. '
            'L’image est le cœur de la publication : regarde les détails visibles '
            'et le contexte donné par l’auteur.',
      FunetPublicationKind.gallery =>
        'Cette galerie de $author regroupe plusieurs images'
            '${short.isEmpty ? '.' : ' autour de : « $short ».'} '
            'Chaque photo contribue à une même histoire visuelle.',
      FunetPublicationKind.video =>
        'Cette vidéo de $author'
            '${short.isEmpty ? '' : ' porte sur : « $short »'}. '
            'Le sujet principal se lit dans le titre/caption et dans ce qui est montré à l’écran.',
      FunetPublicationKind.flowVideo =>
        'Cette vidéo Flow de $author'
            '${short.isEmpty ? '' : ' : « $short »'}. '
            'C’est un format court recommandé pour toi sur FUNET.',
      FunetPublicationKind.photoVideo =>
        'Cette vidéo créée à partir de photos par $author'
            '${short.isEmpty ? '' : ' : « $short »'}. '
            'C’est une séquence animée FUNET publiée comme une vidéo normale.',
      FunetPublicationKind.shortLive => () {
          final source = p.metadata['sourceLiveTitle'] as String?;
          final src = (source != null && source.trim().isNotEmpty)
              ? ' (extrait du Live « $source »)'
              : ' (extrait d’un Live)';
          return 'Ce Short Live de $author$src'
              '${short.isEmpty ? '' : ' montre : « $short »'}. '
              'Retiens qu’il s’agit d’un moment fort découpé d’une session Live.';
        }(),
      FunetPublicationKind.live =>
        'Ce Live de $author'
            '${short.isEmpty ? '' : ' — « $short »'} '
            'est une session en direct. Le sujet et l’ambiance se jouent en temps réel.',
      FunetPublicationKind.discovert => () {
          final title = p.metadata['title'] as String? ?? short;
          return 'Ce Discovert de $author annonce « $title ». '
              'C’est un contenu événementiel / à venir à surveiller sur FUNET.';
        }(),
    };

    return '$core $_importanceAsk';
  }

  /// Réponse à la question d’importance (HITL mémoire — pas d’écriture auto).
  static String? tryImportanceReply(String rawText) {
    final pending = JarvisPublicationInsightStore.instance.pendingImportance;
    if (pending == null) return null;
    final n = rawText
        .toLowerCase()
        .replaceAll(RegExp(r'[’`]'), "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    final yes = n.contains('oui') ||
        n.contains('important') ||
        n.contains('oui c') ||
        n.contains('yes') ||
        n.contains('exact') ||
        n.contains('tout a fait') ||
        n.contains('tout à fait') ||
        n.contains('memorise') ||
        n.contains('mémorise') ||
        n.contains('retenir');
    final no = n.contains('non') ||
        n.contains('pas important') ||
        n.contains('non merci') ||
        n.contains('laisse') ||
        n.contains('no ');

    if (yes && !n.contains('pas important')) {
      JarvisPublicationInsightStore.instance.clear();
      return 'Compris — tu marques « ${pending.kind.discreteLabel} » de '
          '${pending.author} comme utile. '
          'Je ne l’enregistre en mémoire permanente que si tu confirmes '
          'explicitement selon les règles de mémoire FUNET. '
          'Dis « mémorise ça » pour lancer cette confirmation.';
    }
    if (no) {
      JarvisPublicationInsightStore.instance.clear();
      return 'D’accord, je ne traite pas cette publication comme une priorité.';
    }
    return null;
  }
}
