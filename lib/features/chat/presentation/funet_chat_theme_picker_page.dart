import 'package:flutter/material.dart';
import 'package:funet/core/chat/themes/funet_chat_theme.dart';
import 'package:funet/core/chat/themes/funet_chat_theme_background.dart';
import 'package:funet/core/chat/themes/funet_chat_theme_store.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_button.dart';

/// Sélecteur des 5 thèmes animés conversationnels FUNET.
class FunetChatThemePickerPage extends StatelessWidget {
  const FunetChatThemePickerPage({
    super.key,
    this.conversationId,
  });

  final String? conversationId;

  static void open(BuildContext context, {String? conversationId}) {
    openFunetFullscreen(
      context,
      FunetChatThemePickerPage(conversationId: conversationId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FunetChatThemeStore.instance,
      builder: (context, _) {
        final store = FunetChatThemeStore.instance;
        final active = store.idForConversation(conversationId);
        return Scaffold(
          backgroundColor: const Color(0xFF0A0C10),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 12, 8),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => FunetBackNavigation.pop(context),
                        icon: const FunetIcon(FunetSymbols.arrowBack),
                      ),
                      Expanded(
                        child: Text(
                          'Thèmes conversation',
                          style: FunetTypography.titleLarge().copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Text(
                    'Fonds animés FUNET — pas d’images statiques. '
                    'Les bulles s’adaptent automatiquement.',
                    style: FunetTypography.bodySmall(
                      color: FunetColorRoles.secondaryText,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: FunetChatTheme.catalog.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, i) {
                      final theme = FunetChatTheme.catalog[i];
                      final selected = theme.id == active;
                      return _ThemeCard(
                        theme: theme,
                        selected: selected,
                        onTap: () {
                          if (conversationId != null &&
                              conversationId!.isNotEmpty) {
                            store.setForConversation(
                              conversationId!,
                              theme.id,
                            );
                          } else {
                            store.setActive(theme.id);
                          }
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: FunetButton(
                    label: 'Utiliser ce thème',
                    expanded: true,
                    onPressed: () => FunetBackNavigation.pop(context),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.theme,
    required this.selected,
    required this.onTap,
  });

  final FunetChatTheme theme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: FunetMotion.fast,
          curve: FunetMotion.enterCurve,
          height: 132,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? FunetColorRoles.activeIndicator
                  : Colors.white.withOpacity(0.12),
              width: selected ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              FunetChatThemeBackground(themeId: theme.id),
              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            theme.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: theme.isDark
                                  ? Colors.white
                                  : const Color(0xFF141018),
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.35),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            theme.tagline,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.isDark
                                  ? Colors.white70
                                  : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected)
                      const FunetIcon(
                        FunetSymbols.checkCircle,
                        color: FunetColorRoles.activeIndicator,
                        size: 22,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
