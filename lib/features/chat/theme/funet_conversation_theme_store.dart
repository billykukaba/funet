import 'package:flutter/foundation.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/vision/funet_space_theme_store.dart' as space;
import 'package:funet/features/chat/theme/funet_conversation_themes.dart';

/// Préférences thème par conversation — couche minimale.
///
/// `conversationId → FunetConversationThemeId`
/// Défaut : [FunetConversationThemes.defaultTheme] (FUNET Bleu).
///
/// Réutilise [space.FunetSpaceThemeStore.sharedThemeId] pour le slot existant
/// (pas de second backend). Mémoire locale de session.
class FunetConversationThemeStore extends ChangeNotifier {
  FunetConversationThemeStore._();

  static final FunetConversationThemeStore instance =
      FunetConversationThemeStore._();

  final Map<String, FunetConversationThemeId> _byConversation = {};

  FunetConversationThemeId idFor(String conversationId) {
    return _byConversation[conversationId] ??
        FunetConversationThemes.defaultTheme.id;
  }

  FunetConversationTheme themeFor(String conversationId) {
    return FunetConversationThemes.fromId(idFor(conversationId));
  }

  void setTheme(String conversationId, FunetConversationThemeId id) {
    _byConversation[conversationId] = id;
    final theme = FunetConversationThemes.fromId(id);

    // Slot existant — pas de nouveau repository.
    space.FunetSpaceThemeStore.instance.prepareConversationVisualSlots(
      conversationId: conversationId,
      sharedThemeId: id.name,
    );
    space.FunetSpaceThemeStore.instance.setConversationBackground(
      conversationId,
      FunetBackgroundConfig(
        kind: FunetBackgroundKind.gradient,
        gradientColors: [theme.background, theme.backgroundSecondary],
        scrimOpacity: 0.05,
      ),
    );
    notifyListeners();
  }

  /// Restaure depuis le slot partagé s’il existe déjà.
  void hydrateFromSpaceStore(String conversationId) {
    final shared = space.FunetSpaceThemeStore.instance
        .conversationTheme(conversationId)
        ?.sharedThemeId;
    if (shared == null || shared.isEmpty) return;
    for (final id in FunetConversationThemeId.values) {
      if (id.name == shared) {
        _byConversation[conversationId] = id;
        return;
      }
    }
  }
}
