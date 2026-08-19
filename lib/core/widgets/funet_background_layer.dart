import 'package:flutter/material.dart';
import 'package:funet/core/chat/themes/funet_chat_theme_background.dart';
import 'package:funet/core/chat/themes/funet_chat_theme_store.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/vision/funet_space_theme_store.dart';

/// Fond personnalisable derrière le contenu — s’adapte à la messagerie.
///
/// Chat : thèmes animés procéduraux ([FunetChatThemeStore]).
/// Autres espaces : [FunetBackgroundStore] / conversation override.
class FunetBackgroundLayer extends StatelessWidget {
  const FunetBackgroundLayer({
    super.key,
    required this.scope,
    required this.child,
    this.conversationId,
  });

  final FunetBackgroundScope scope;
  final Widget child;

  /// Thème indépendant par conversation (Chat uniquement).
  final String? conversationId;

  @override
  Widget build(BuildContext context) {
    // Conversation ouverte = thème animé (par conversationId).
    // Liste Chat (sans conversationId) = fond sombre standard (FUNET noir).
    if (scope == FunetBackgroundScope.chat &&
        conversationId != null &&
        conversationId!.isNotEmpty) {
      return ListenableBuilder(
        listenable: FunetChatThemeStore.instance,
        builder: (context, _) {
          final store = FunetChatThemeStore.instance;
          final theme = store.themeForConversation(conversationId);
          return Stack(
            fit: StackFit.expand,
            children: [
              FunetChatThemeBackground(
                themeId: theme.id,
                pulse: store.pulse,
              ),
              child,
            ],
          );
        },
      );
    }

    return ListenableBuilder(
      listenable: Listenable.merge([
        FunetBackgroundStore.instance,
        FunetSpaceThemeStore.instance,
      ]),
      builder: (context, _) {
        final cfg = conversationId != null && conversationId!.isNotEmpty
            ? FunetSpaceThemeStore.instance
                .resolvedConversationBackground(conversationId!)
            : FunetBackgroundStore.instance.resolved(scope);
        return Stack(
          fit: StackFit.expand,
          children: [
            _BackgroundVisual(config: cfg),
            child,
          ],
        );
      },
    );
  }
}

class _BackgroundVisual extends StatelessWidget {
  const _BackgroundVisual({required this.config});

  final FunetBackgroundConfig config;

  @override
  Widget build(BuildContext context) {
    final scrim = config.scrimOpacity.clamp(0.0, 0.85);
    Widget layer;

    if (config.customImageBytes != null) {
      layer = DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: MemoryImage(config.customImageBytes!),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(scrim),
              BlendMode.darken,
            ),
          ),
        ),
      );
    } else if (config.wallpaperUrl != null) {
      layer = DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(config.wallpaperUrl!),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(scrim),
              BlendMode.darken,
            ),
          ),
        ),
      );
    } else if (config.kind == FunetBackgroundKind.video &&
        config.videoUrl != null &&
        config.videoUrl!.isNotEmpty) {
      layer = ColoredBox(
        color: FunetColors.background,
        child: Center(
          child: FunetIcon(
            FunetSymbols.videocam,
            size: 48,
            color: Colors.white.withOpacity(0.15),
          ),
        ),
      );
    } else if (config.kind == FunetBackgroundKind.gradient &&
        config.gradientColors != null &&
        config.gradientColors!.length >= 2) {
      layer = DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: config.gradientColors!,
          ),
        ),
      );
    } else {
      final base = config.solidColor ?? FunetColors.background;
      layer = ColoredBox(color: base);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        layer,
        if (config.kind == FunetBackgroundKind.image ||
            config.kind == FunetBackgroundKind.video ||
            (config.customImageBytes != null) ||
            (config.wallpaperUrl != null))
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.18),
                  Colors.transparent,
                  Colors.black.withOpacity(0.28),
                ],
                stops: const [0, 0.45, 1],
              ),
            ),
          ),
      ],
    );
  }
}
