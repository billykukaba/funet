import 'package:flutter/material.dart';
import 'package:funet/core/interactions/home_publication_pulse_bus.dart';
import 'package:funet/core/live/funet_live_session_store.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/models/publication_reactions.dart';
import 'package:funet/core/navigation/funet_hero_tags.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/publications/funet_publication_kind.dart';
import 'package:funet/core/publications/widgets/publication_card_footer.dart';
import 'package:funet/core/publications/widgets/publication_type_label.dart';
import 'package:funet/core/theme/funet_celebration.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_reaction_chrome.dart';
import 'package:funet/core/video/funet_home_video_surface.dart';
import 'package:funet/core/widgets/funet_double_tap_burst.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/core/widgets/funet_publication_corner_accent.dart';
import 'package:funet/core/widgets/publications/discovert_content.dart';
import 'package:funet/core/widgets/publications/futext_content.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/widgets/home_author_header.dart';
import 'package:funet/features/home/presentation/widgets/home_explore_layout.dart';
import 'package:funet/features/home/presentation/widgets/home_photo_gallery.dart';
import 'package:funet/features/home/presentation/widgets/home_publication_with_reactions.dart';
import 'package:funet/features/media/presentation/funet_media_viewer_page.dart';

/// Carte publication Home — type discret · contenu · réactions · JARVIS.
class HomePublicationCard extends StatelessWidget {
  const HomePublicationCard({super.key, required this.post});

  final Publication post;

  @override
  Widget build(BuildContext context) {
    final reactions = PublicationReactions.forPublication(context, post);
    final layout = HomeExploreLayout.kindFor(post);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxWidth = HomeExploreLayout.maxFeedWidth(screenWidth);
    final pubCtx = FunetPublicationContext.fromPublication(post);
    final kind = post.fromEndedLive
        ? FunetPublicationKind.live
        : layout == HomeExploreLayoutKind.photoFusion
            ? FunetPublicationKind.gallery
            : pubCtx.kind;
    final liveWhen = post.liveEndedAt != null
        ? _formatLiveWhen(post.liveEndedAt!)
        : null;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PublicationTypeLabel(kind: kind, subtitle: liveWhen),
            switch (layout) {
              HomeExploreLayoutKind.longVideo => _LongVideoLayout(
                  post: post,
                  reactions: reactions,
                  publication: pubCtx,
                ),
              HomeExploreLayoutKind.discovert => _DiscovertLayout(
                  post: post,
                  reactions: reactions,
                  publication: pubCtx,
                ),
              HomeExploreLayoutKind.fuWrite => _FuWriteLayout(
                  post: post,
                  reactions: reactions,
                  publication: pubCtx,
                ),
              HomeExploreLayoutKind.photo => _PhotoLayout(
                  post: post,
                  reactions: reactions,
                  publication: pubCtx,
                ),
              HomeExploreLayoutKind.photoFusion => _PhotoFusionLayout(
                  post: post,
                  reactions: reactions,
                  publication: FunetPublicationContext(
                    publicationId: post.id,
                    kind: FunetPublicationKind.gallery,
                    author: post.authorName,
                    content: post.caption,
                    mediaUrl: post.mediaUrl,
                  ),
                ),
            },
          ],
        ),
      ),
    );
  }
}

String _formatLiveWhen(DateTime at) {
  final now = DateTime.now();
  final local = at.toLocal();
  final sameDay = now.year == local.year &&
      now.month == local.month &&
      now.day == local.day;
  final yesterday = DateTime(now.year, now.month, now.day)
      .subtract(const Duration(days: 1));
  final wasYesterday = yesterday.year == local.year &&
      yesterday.month == local.month &&
      yesterday.day == local.day;
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');
  if (sameDay) return 'Aujourd’hui $hh:$mm';
  if (wasYesterday) return 'Hier $hh:$mm';
  return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')} $hh:$mm';
}

class _ViewsLabel extends StatelessWidget {
  const _ViewsLabel({required this.views});

  final int views;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 4),
      child: Text(
        '$views vues',
        style: TextStyle(
          fontSize: 12,
          color: Colors.white.withOpacity(0.55),
        ),
      ),
    );
  }
}

class _LongVideoLayout extends StatelessWidget {
  const _LongVideoLayout({
    required this.post,
    required this.reactions,
    required this.publication,
  });

  final Publication post;
  final List<ReactionAction> reactions;
  final FunetPublicationContext publication;

  @override
  Widget build(BuildContext context) {
    final video = FunetHomeVideoSurface(
      videoId: 'home-pub-${post.id}',
      mediaUrl: post.mediaUrl,
      reactions: reactions,
      aspectRatio: 16 / 9,
      duration: const Duration(seconds: 32),
      publication: publication,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeAuthorHeader(post: post),
        if (post.showPublicationCornerAccents)
          FunetPublicationCornerAccent(
            borderRadius: BorderRadius.circular(FunetRadius.image),
            child: video,
          )
        else
          video,
        _ViewsLabel(views: post.views),
        if (post.fromEndedLive) _DeleteEndedLiveAction(post: post),
      ],
    );
  }
}

class _DeleteEndedLiveAction extends StatelessWidget {
  const _DeleteEndedLiveAction({required this.post});

  final Publication post;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        onPressed: () async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: const Color(0xFF1A1F28),
              title: const Text('Supprimer le Live ?'),
              content: const Text(
                'L’enregistrement publié sera retiré de Home.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Annuler'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Supprimer'),
                ),
              ],
            ),
          );
          if (ok == true && context.mounted) {
            FunetLiveSessionStore.instance.deletePublishedLive(post.id);
          }
        },
        child: Text(
          'Supprimer le Live',
          style: TextStyle(
            color: Colors.white.withOpacity(0.45),
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _DiscovertLayout extends StatelessWidget {
  const _DiscovertLayout({
    required this.post,
    required this.reactions,
    required this.publication,
  });

  final Publication post;
  final List<ReactionAction> reactions;
  final FunetPublicationContext publication;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeAuthorHeader(post: post),
        HomePublicationWithReactions(
          mediaAspectRatio: 16 / 9,
          reactions: reactions,
          media: FunetDoubleTapHost(
            kind: FunetCelebrationSignature.favorite,
            enabled: true,
            onDoubleTap: () {
              HomePublicationPulseBus.pulseFavorite(post.id);
            },
            child: FunetPressable(
              scale: FunetMotion.cardPressScale,
              onTap: () {
                final tag = FunetHeroTags.media(post.id);
                FunetMediaViewerPage.open(
                  context,
                  imageUrl: post.mediaUrl,
                  heroTag: tag,
                );
              },
              child: FunetPublicationCornerAccent(
                borderRadius: BorderRadius.circular(14),
                child: Hero(
                  tag: FunetHeroTags.media(post.id),
                  child: Material(
                    type: MaterialType.transparency,
                    child: DiscovertContent(
                      title: post.discovertTitle ?? 'Upcoming Event',
                      caption: post.caption,
                      mediaUrl: post.mediaUrl,
                      eventTime: post.eventTime,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        PublicationCardFooter(
          publication: publication,
          reactions: const [],
          showReactions: false,
        ),
        _ViewsLabel(views: post.views),
      ],
    );
  }
}

class _FuWriteLayout extends StatelessWidget {
  const _FuWriteLayout({
    required this.post,
    required this.reactions,
    required this.publication,
  });

  final Publication post;
  final List<ReactionAction> reactions;
  final FunetPublicationContext publication;

  String get _handle {
    final slug = post.authorName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    return '@${slug.isEmpty ? 'funet' : slug}';
  }

  String get _relativeTime {
    const options = ['12m', '1h', '2h', '5h', '1j', '2j'];
    return options[post.id.hashCode.abs() % options.length];
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final isNarrow = screenW < 480;
    final aesthetic = post.fuTextAesthetic;

    return LayoutBuilder(
      builder: (context, constraints) {
        final factor = HomeExploreLayout.fuWriteWidthFactorFor(
          screenW,
          aesthetic: aesthetic,
        );
        final contentW = constraints.maxWidth * factor;
        final left = HomeExploreLayout.contentLeftInset(
          maxWidth: constraints.maxWidth,
          contentWidth: contentW,
          bias: -0.28,
        );

        return Padding(
          padding: EdgeInsets.only(left: left),
          child: SizedBox(
            width: contentW,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Futext : pas de coins bleus FUNET.
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
                  child: GestureDetector(
                    onTap: () =>
                        ProfileNavigation.openPublication(context, post),
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: isNarrow ? 18 : 20,
                          backgroundImage: NetworkImage(post.authorAvatar),
                        ),
                        SizedBox(width: isNarrow ? 10 : 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: post.authorName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                        color: Colors.white,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' $_handle',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 13,
                                        color: Colors.white.withOpacity(0.45),
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' · $_relativeTime',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 13,
                                        color: Colors.white.withOpacity(0.4),
                                      ),
                                    ),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              if (aesthetic != null)
                                FuTextBody(
                                  text: post.caption,
                                  aesthetic: aesthetic,
                                )
                              else
                                Text(
                                  post.caption,
                                  style: TextStyle(
                                    fontSize: isNarrow ? 14.5 : 15,
                                    height: 1.4,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.white.withOpacity(0.92),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                PublicationCardFooter(
                  publication: publication,
                  reactions: reactions,
                  buttonSize: isNarrow
                      ? FunetReactionChrome.videoButtonSize
                      : FunetReactionChrome.homeButtonSize,
                  spacing: FunetReactionChrome.homeSpacing,
                ),
                const SizedBox(height: 10),
                Divider(
                  height: 1,
                  thickness: 0.6,
                  color: Colors.white.withOpacity(0.1),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PhotoLayout extends StatelessWidget {
  const _PhotoLayout({
    required this.post,
    required this.reactions,
    required this.publication,
  });

  final Publication post;
  final List<ReactionAction> reactions;
  final FunetPublicationContext publication;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeAuthorHeader(post: post),
        LayoutBuilder(
          builder: (context, constraints) {
            final screenW = MediaQuery.sizeOf(context).width;
            final photoWidth = constraints.maxWidth *
                HomeExploreLayout.photoWidthFactorFor(screenW);
            final left = HomeExploreLayout.contentLeftInset(
              maxWidth: constraints.maxWidth,
              contentWidth: photoWidth,
            );
            return Padding(
              padding: EdgeInsets.only(left: left),
              child: SizedBox(
                width: photoWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    FunetPublicationCornerAccent(
                      borderRadius: BorderRadius.circular(FunetRadius.image),
                      child: AspectRatio(
                        aspectRatio: HomeExploreLayout.photoAspectRatio,
                        child: Builder(
                          builder: (context) {
                            final heroTag = FunetHeroTags.media(post.id);
                            return FunetDoubleTapHost(
                              kind: FunetCelebrationSignature.like,
                              onDoubleTap: () {
                                HomePublicationPulseBus.pulseLike(post.id);
                              },
                              child: FunetPressable(
                                scale: FunetMotion.cardPressScale,
                                onTap: () => FunetMediaViewerPage.open(
                                  context,
                                  imageUrl: post.mediaUrl,
                                  heroTag: heroTag,
                                ),
                                child: Hero(
                                  tag: heroTag,
                                  child: Material(
                                    type: MaterialType.transparency,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        FunetRadius.image,
                                      ),
                                      child: Image.network(
                                        post.mediaUrl,
                                        fit: BoxFit.cover,
                                        filterQuality: FilterQuality.medium,
                                        cacheWidth: (photoWidth *
                                                MediaQuery.devicePixelRatioOf(
                                                    context))
                                            .round()
                                            .clamp(240, 900),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    PublicationCardFooter(
                      publication: publication,
                      reactions: reactions,
                      buttonSize: FunetReactionChrome.homeButtonSize,
                      spacing: FunetReactionChrome.homeSpacing,
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _ViewsLabel(views: post.views),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _PhotoFusionLayout extends StatelessWidget {
  const _PhotoFusionLayout({
    required this.post,
    required this.reactions,
    required this.publication,
  });

  final Publication post;
  final List<ReactionAction> reactions;
  final FunetPublicationContext publication;

  @override
  Widget build(BuildContext context) {
    final urls = HomeExploreLayout.galleryUrlsFor(post);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeAuthorHeader(post: post),
        LayoutBuilder(
          builder: (context, constraints) {
            final screenW = MediaQuery.sizeOf(context).width;
            final photoWidth = constraints.maxWidth *
                HomeExploreLayout.photoWidthFactorFor(screenW);
            final left = HomeExploreLayout.contentLeftInset(
              maxWidth: constraints.maxWidth,
              contentWidth: photoWidth,
            );
            return Padding(
              padding: EdgeInsets.only(left: left),
              child: SizedBox(
                width: photoWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Coins bleus gérés par photo active dans [HomePhotoGallery].
                    HomePhotoGallery(
                      imageUrls: urls,
                      publicationId: post.id,
                      onOpenIndex: (index) {
                        FunetMediaViewerPage.open(
                          context,
                          imageUrl: urls[index],
                          imageUrls: urls,
                          initialIndex: index,
                          heroTag: FunetHeroTags.media(post.id, index: index),
                          heroTagForIndex: (i) =>
                              FunetHeroTags.media(post.id, index: i),
                        );
                      },
                    ),
                    PublicationCardFooter(
                      publication: publication,
                      reactions: reactions,
                      buttonSize: FunetReactionChrome.homeButtonSize,
                      spacing: FunetReactionChrome.homeSpacing,
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _ViewsLabel(views: post.views),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
