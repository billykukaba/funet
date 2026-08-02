import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_background_store.dart';

/// Espaces FUNET à thème indépendant.
///
/// Changer le thème d’un espace ne doit jamais altérer les autres.
enum FunetThemeSpace {
  home,
  flow,
  discover,
  chat,
  fusion,
  me,
}

extension FunetThemeSpaceScope on FunetThemeSpace {
  FunetBackgroundScope get backgroundScope => switch (this) {
        FunetThemeSpace.home || FunetThemeSpace.discover =>
          FunetBackgroundScope.home,
        FunetThemeSpace.flow => FunetBackgroundScope.flow,
        FunetThemeSpace.chat => FunetBackgroundScope.chat,
        FunetThemeSpace.fusion => FunetBackgroundScope.fusion,
        FunetThemeSpace.me => FunetBackgroundScope.profile,
      };
}

/// Thème d’une conversation — isolé du Chat global et des autres threads.
@immutable
class FunetConversationTheme {
  const FunetConversationTheme({
    required this.conversationId,
    this.background,
    this.accentColor,
    this.animatedWallpaperId,
    this.sharedThemeId,
  });

  final String conversationId;
  final FunetBackgroundConfig? background;
  final Color? accentColor;

  /// Slot futur : fonds animés / effets (id catalogue).
  final String? animatedWallpaperId;

  /// Slot futur : thèmes Premium partagés.
  final String? sharedThemeId;

  bool get hasCustomLook =>
      (background?.hasVisual ?? false) ||
      accentColor != null ||
      (animatedWallpaperId != null && animatedWallpaperId!.isNotEmpty) ||
      (sharedThemeId != null && sharedThemeId!.isNotEmpty);

  FunetConversationTheme copyWith({
    FunetBackgroundConfig? background,
    Color? accentColor,
    String? animatedWallpaperId,
    String? sharedThemeId,
    bool clearBackground = false,
    bool clearAccent = false,
    bool clearAnimated = false,
    bool clearShared = false,
  }) {
    return FunetConversationTheme(
      conversationId: conversationId,
      background: clearBackground ? null : (background ?? this.background),
      accentColor: clearAccent ? null : (accentColor ?? this.accentColor),
      animatedWallpaperId: clearAnimated
          ? null
          : (animatedWallpaperId ?? this.animatedWallpaperId),
      sharedThemeId:
          clearShared ? null : (sharedThemeId ?? this.sharedThemeId),
    );
  }
}

/// Store de thèmes indépendants — espaces + conversations.
///
/// Délègue les fonds d’espace à [FunetBackgroundStore] pour rester compatible.
/// Les thèmes de conversation sont stockés séparément et n’écrasent jamais
/// le thème Chat global ni les autres espaces.
class FunetSpaceThemeStore extends ChangeNotifier {
  FunetSpaceThemeStore._();
  static final FunetSpaceThemeStore instance = FunetSpaceThemeStore._();

  final Map<String, FunetConversationTheme> _conversations = {};

  FunetConversationTheme? conversationTheme(String conversationId) =>
      _conversations[conversationId];

  /// Fond résolu pour une conversation : override thread → Chat → global.
  FunetBackgroundConfig resolvedConversationBackground(String conversationId) {
    final local = _conversations[conversationId]?.background;
    if (local != null && local.hasVisual) return local;
    return FunetBackgroundStore.instance.resolved(FunetBackgroundScope.chat);
  }

  void setConversationBackground(
    String conversationId,
    FunetBackgroundConfig config,
  ) {
    final prev = _conversations[conversationId] ??
        FunetConversationTheme(conversationId: conversationId);
    _conversations[conversationId] = prev.copyWith(background: config);
    notifyListeners();
  }

  void setConversationAccent(String conversationId, Color? color) {
    final prev = _conversations[conversationId] ??
        FunetConversationTheme(conversationId: conversationId);
    _conversations[conversationId] = prev.copyWith(
      accentColor: color,
      clearAccent: color == null,
    );
    notifyListeners();
  }

  /// Prépare un thème animé / partagé (catalogue futur) sans l’activer côté rendu.
  void prepareConversationVisualSlots({
    required String conversationId,
    String? animatedWallpaperId,
    String? sharedThemeId,
  }) {
    final prev = _conversations[conversationId] ??
        FunetConversationTheme(conversationId: conversationId);
    _conversations[conversationId] = prev.copyWith(
      animatedWallpaperId: animatedWallpaperId,
      sharedThemeId: sharedThemeId,
      clearAnimated: animatedWallpaperId == null,
      clearShared: sharedThemeId == null,
    );
    notifyListeners();
  }

  void clearConversationTheme(String conversationId) {
    if (_conversations.remove(conversationId) != null) {
      notifyListeners();
    }
  }

  /// Applique un fond à un espace — n’affecte aucune conversation.
  void setSpaceBackground(FunetThemeSpace space, FunetBackgroundConfig config) {
    final bg = FunetBackgroundStore.instance;
    final scope = space.backgroundScope;
    switch (config.kind) {
      case FunetBackgroundKind.solid:
        if (config.solidColor != null) {
          bg.setSolidColor(scope, config.solidColor!);
        }
      case FunetBackgroundKind.gradient:
        if (config.gradientColors != null) {
          bg.setGradient(scope, config.gradientColors!);
        }
      case FunetBackgroundKind.image:
        if (config.customImageBytes != null) {
          bg.setCustomImage(scope, config.customImageBytes!);
        } else {
          bg.setWallpaper(scope, config.wallpaperUrl);
        }
      case FunetBackgroundKind.video:
        bg.setVideoUrl(scope, config.videoUrl);
    }
    // FunetBackgroundStore notifie déjà ; on relaie pour les écouteurs vision.
    notifyListeners();
  }
}
