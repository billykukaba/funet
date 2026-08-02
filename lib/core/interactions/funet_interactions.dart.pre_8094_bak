import 'package:flutter/material.dart';
import 'package:funet/core/interactions/discovert_favorites_store.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/interactions/ui/funet_comments_sheet.dart';
import 'package:funet/core/interactions/ui/funet_likes_sheet.dart';
import 'package:funet/core/interactions/ui/funet_more_sheet.dart';
import 'package:funet/core/interactions/ui/funet_search_page.dart';
import 'package:funet/core/interactions/ui/funet_share_sheet.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';

enum FunetSearchScope {
  home,
  flow,
  live,
  ranking,
  explore,
  chat,
  discovert,
  profile,
  fusion,
}

abstract final class FunetInteractions {
  static void openSearch(
    BuildContext context, {
    FunetSearchScope scope = FunetSearchScope.home,
    String? hint,
    String? initialQuery,
  }) {
    openFunetFullscreen(
      context,
      FunetSearchPage(
        scope: scope,
        hint: hint,
        initialQuery: initialQuery,
      ),
    );
  }

  static void openComments(BuildContext context, FunetContentTarget target) {
    showFunetCommentsSheet(context, target: target);
  }

  static void openLikers(BuildContext context, FunetContentTarget target) {
    showFunetLikesSheet(context, target: target);
  }

  static void openShare(BuildContext context, FunetContentTarget target) {
    showFunetShareSheet(context, target: target);
  }

  static void openMore(BuildContext context, FunetContentTarget target) {
    showFunetMoreSheet(context, target: target);
  }

  static void downloadContent(
    BuildContext context,
    FunetContentTarget target,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Téléchargement · ${target.title}'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0C2E38),
      ),
    );
  }

  static void toggleDiscovertFavorite(
    BuildContext context,
    Publication post, {
    bool showSavedSnack = true,
  }) {
    DiscovertFavoritesStore.toggle(post);
    if (showSavedSnack && DiscovertFavoritesStore.isSaved(post.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Discovert enregistré dans Favoris'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
