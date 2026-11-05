import 'package:flutter/material.dart';
import 'package:funet/core/download/funet_download_exceptions.dart';
import 'package:funet/core/download/funet_signed_download_router.dart';
import 'package:funet/core/download/funet_signed_output_sink.dart';
import 'package:funet/core/download/funet_video_download_service.dart';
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
  /// Routeur injectable (tests) — défaut créé à la première utilisation.
  static FunetSignedDownloadRouter? downloadRouterOverride;

  /// Compat tests / anciens hooks vidéo.
  static FunetVideoDownloadService? downloadServiceOverride;

  static FunetSignedDownloadRouter get _downloadRouter {
    if (downloadRouterOverride != null) return downloadRouterOverride!;
    if (downloadServiceOverride != null) {
      return FunetSignedDownloadRouter(videoService: downloadServiceOverride);
    }
    return FunetSignedDownloadRouter();
  }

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

  /// Téléchargement signé : photo (PNG) ou vidéo selon le média réel.
  ///
  /// Aucun chemin ne livre une photo sans signature.
  static Future<void> downloadContent(
    BuildContext context,
    FunetContentTarget target,
  ) async {
    final messenger = ScaffoldMessenger.of(context);

    if (!target.supportsDownload) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Téléchargement non autorisé pour ce contenu.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFF0C2E38),
        ),
      );
      return;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text('Préparation du téléchargement signé · ${target.title}'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0C2E38),
      ),
    );

    try {
      final result = await _downloadRouter.downloadSigned(target);
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(_successMessage(result)),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF0C2E38),
        ),
      );
    } on FunetDownloadException catch (e) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(e.message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF3A1515),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Échec du téléchargement signé · $e'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF3A1515),
        ),
      );
    }
  }

  static String _successMessage(FunetSignedDownloadResult result) {
    final isProbe = result.composition.fileExtension == 'funetsig' ||
        result.composition.mimeType.contains('funet-signed-probe');
    final creator = result.creatorName;
    final who = (creator == null || creator.isEmpty) ? 'FUNET' : creator;
    final mediaLabel = result.isPhoto ? 'photo signée' : 'vidéo signée';

    if (isProbe) {
      return 'Export de preuve technique uniquement (pas un MP4 galerie) · $who';
    }

    switch (result.save.kind) {
      case FunetSignedSaveKind.browserDownload:
        return 'Téléchargement navigateur démarré · $mediaLabel · $who';
      case FunetSignedSaveKind.userDownloadsFolder:
        final path = result.save.path;
        return path == null
            ? '${_cap(mediaLabel)} enregistrée dans Téléchargements · $who'
            : '${_cap(mediaLabel)} · $who\n$path';
      case FunetSignedSaveKind.temporaryCache:
        final path = result.save.path;
        return path == null
            ? '${_cap(mediaLabel)} en cache app (pas la galerie) · $who'
            : '${_cap(mediaLabel)} en cache (pas la galerie) · $who\n$path';
      case FunetSignedSaveKind.none:
        return 'Encodage signé OK mais non sauvegardé · $who';
    }
  }

  static String _cap(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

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
