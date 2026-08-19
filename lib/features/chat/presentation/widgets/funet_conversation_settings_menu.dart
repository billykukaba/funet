import 'package:flutter/material.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/voice/jarvis_voice_preferences.dart';
import 'package:funet/core/widgets/funet_action_tile.dart';
import 'package:funet/core/widgets/funet_feedback.dart';
import 'package:funet/core/widgets/funet_premium_overlays.dart';
import 'package:funet/features/chat/presentation/funet_chat_theme_picker_page.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';

/// Menu ⋮ — paramètres de conversation (premium).
Future<void> showFunetConversationSettingsMenu({
  required BuildContext context,
  required UserProfile peer,
  required String conversationId,
  required VoidCallback onSearch,
  VoidCallback? onClearConversation,
}) {
  final reduce = FunetMotion.reduce(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withOpacity(0.42),
    transitionDuration: reduce ? Duration.zero : FunetMotion.medium,
    pageBuilder: (ctx, anim, secondary) {
      return SafeArea(
        child: Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 52, 10, 16),
            child: _ConversationSettingsPanel(
              peer: peer,
              conversationId: conversationId,
              onSearch: onSearch,
              onClearConversation: onClearConversation,
            ),
          ),
        ),
      );
    },
    transitionBuilder: (ctx, animation, secondary, child) {
      if (reduce) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: FunetMotion.standardCurve,
        reverseCurve: FunetMotion.accelerate,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, -0.03),
            end: Offset.zero,
          ).animate(curved),
          child: ScaleTransition(
            alignment: Alignment.topRight,
            scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}

class _ConversationSettingsPanel extends StatelessWidget {
  const _ConversationSettingsPanel({
    required this.peer,
    required this.conversationId,
    required this.onSearch,
    this.onClearConversation,
  });

  final UserProfile peer;
  final String conversationId;
  final VoidCallback onSearch;
  final VoidCallback? onClearConversation;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final maxH = size.height * 0.72;
    final maxW = size.width < 380 ? size.width - 24.0 : 340.0;

    return Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW, maxHeight: maxH),
        child: DecoratedBox(
          decoration: funetMenuDecoration().copyWith(
            borderRadius: BorderRadius.circular(FunetRadius.l),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(FunetRadius.l),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 4, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Paramètres de la conversation',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: FunetColorRoles.textPrimary,
                              ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Fermer',
                        onPressed: () => FunetBackNavigation.pop(context),
                        icon: const FunetIcon(
                          FunetSymbols.close,
                          color: FunetColorRoles.neutralIcon,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                    children: [
                      FunetActionTile(
                        icon: FunetSymbols.wallpaper,
                        label: 'Thème de la conversation',
                        onTap: () {
                          FunetBackNavigation.pop(context);
                          FunetChatThemePickerPage.open(
                            context,
                            conversationId: conversationId,
                          );
                        },
                      ),
                      FunetActionTile(
                        icon: FunetSymbols.search,
                        label: 'Rechercher dans la conversation',
                        onTap: () {
                          FunetBackNavigation.pop(context);
                          onSearch();
                        },
                      ),
                      FunetActionTile(
                        icon: FunetSymbols.notifications,
                        label: 'Notifications',
                        onTap: () {
                          FunetBackNavigation.pop(context);
                          _showNotificationsSheet(context);
                        },
                      ),
                      FunetActionTile(
                        icon: FunetSymbols.image,
                        label: 'Médias, fichiers et liens',
                        onTap: () {
                          FunetBackNavigation.pop(context);
                          showFunetFeedback(
                            context,
                            message: 'Médias de la conversation — bientôt.',
                          );
                        },
                      ),
                      FunetActionTile(
                        icon: FunetSymbols.favorite,
                        label: 'Messages favoris',
                        onTap: () {
                          FunetBackNavigation.pop(context);
                          showFunetFeedback(
                            context,
                            message: 'Messages favoris — bientôt.',
                          );
                        },
                      ),
                      FunetActionTile(
                        icon: FunetSymbols.pushPin,
                        label: 'Messages épinglés',
                        onTap: () {
                          FunetBackNavigation.pop(context);
                          showFunetFeedback(
                            context,
                            message: 'Messages épinglés — bientôt.',
                          );
                        },
                      ),
                      FunetActionTile(
                        icon: FunetSymbols.person,
                        label: 'Voir le profil',
                        onTap: () {
                          FunetBackNavigation.pop(context);
                          ProfileNavigation.openUser(context, peer);
                        },
                      ),
                      FunetActionTile(
                        icon: FunetSymbols.jarvis,
                        label: 'JARVIS',
                        subtitle: 'Préférences pour cette conversation',
                        onTap: () {
                          FunetBackNavigation.pop(context);
                          _openJarvisPrefs(context);
                        },
                      ),
                      FunetActionTile(
                        icon: FunetSymbols.shield,
                        label: 'Confidentialité et sécurité',
                        onTap: () {
                          FunetBackNavigation.pop(context);
                          _showPrivacySheet(context);
                        },
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: Divider(height: 1),
                      ),
                      FunetActionTile(
                        icon: FunetSymbols.delete,
                        label: 'Effacer la conversation',
                        destructive: true,
                        onTap: () async {
                          FunetBackNavigation.pop(context);
                          final ok = await showFunetDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Effacer la conversation ?'),
                              content: const Text(
                                'Les messages affichés ici seront retirés '
                                'de cet appareil.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Annuler'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Effacer'),
                                ),
                              ],
                            ),
                          );
                          if (ok == true) onClearConversation?.call();
                        },
                      ),
                      FunetActionTile(
                        icon: FunetSymbols.info,
                        label: 'Informations',
                        onTap: () {
                          FunetBackNavigation.pop(context);
                          showFunetFeedback(
                            context,
                            message: 'Conversation avec ${peer.displayName}',
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showNotificationsSheet(BuildContext context) {
    showFunetSheet(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const FunetSheetHeader(title: 'Notifications'),
          FunetActionTile(
            icon: FunetSymbols.notificationsActive,
            label: 'Notifications activées',
            onTap: () {
              FunetBackNavigation.pop(context);
              showFunetFeedback(context, message: 'Notifications activées');
            },
          ),
          FunetActionTile(
            icon: FunetSymbols.notificationsOff,
            label: 'Notifications désactivées',
            onTap: () {
              FunetBackNavigation.pop(context);
              showFunetFeedback(context, message: 'Notifications désactivées');
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  void _showPrivacySheet(BuildContext context) {
    showFunetSheet(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const FunetSheetHeader(title: 'Confidentialité et sécurité'),
          FunetActionTile(
            icon: FunetSymbols.block,
            label: 'Bloquer',
            destructive: true,
            onTap: () {
              FunetBackNavigation.pop(context);
              showFunetFeedback(
                context,
                message: 'Blocage — confirmation bientôt disponible.',
              );
            },
          ),
          FunetActionTile(
            icon: FunetSymbols.report,
            label: 'Signaler',
            destructive: true,
            onTap: () {
              FunetBackNavigation.pop(context);
              showFunetFeedback(
                context,
                message: 'Signalement — confirmation bientôt disponible.',
              );
            },
          ),
          FunetActionTile(
            icon: FunetSymbols.lock,
            label: 'Confidentialité',
            onTap: () {
              FunetBackNavigation.pop(context);
              showFunetFeedback(
                context,
                message: 'Options de confidentialité — bientôt.',
              );
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  void _openJarvisPrefs(BuildContext context) {
    final prefs = JarvisVoicePreferences.instance;
    showFunetSheet(
      context,
      child: ListenableBuilder(
        listenable: prefs,
        builder: (context, _) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const FunetSheetHeader(
                title: 'JARVIS',
                subtitle: 'Préférences liées à cette conversation',
              ),
              FunetActionTile(
                icon: FunetSymbols.volumeUp,
                label: 'Réponses vocales',
                subtitle: switch (prefs.replyPreference) {
                  JarvisVoiceReplyPreference.always => 'Toujours',
                  JarvisVoiceReplyPreference.afterVoiceOnly =>
                    'Après une question vocale',
                  JarvisVoiceReplyPreference.never => 'Jamais',
                },
                onTap: () {
                  final next = switch (prefs.replyPreference) {
                    JarvisVoiceReplyPreference.always =>
                      JarvisVoiceReplyPreference.afterVoiceOnly,
                    JarvisVoiceReplyPreference.afterVoiceOnly =>
                      JarvisVoiceReplyPreference.never,
                    JarvisVoiceReplyPreference.never =>
                      JarvisVoiceReplyPreference.always,
                  };
                  prefs.setReplyPreference(next);
                },
              ),
              FunetActionTile(
                icon: FunetSymbols.tune,
                label: 'Mode assistant',
                subtitle: prefs.mode.name,
                onTap: () {
                  const modes = JarvisAssistantMode.values;
                  final i = modes.indexOf(prefs.mode);
                  prefs.setMode(modes[(i + 1) % modes.length]);
                },
              ),
              FunetActionTile(
                icon: FunetSymbols.storage,
                label: 'Mémoire conversationnelle',
                subtitle: prefs.memoryEnabled ? 'Activée' : 'Désactivée',
                onTap: () => prefs.setMemoryEnabled(!prefs.memoryEnabled),
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
    );
  }
}
