import 'package:flutter/material.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/models/publication_reactions.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/core/widgets/publications/discovert_content.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/widgets/home_author_header.dart';
import 'package:funet/features/home/presentation/widgets/home_explore_layout.dart';
import 'package:funet/features/home/presentation/widgets/home_photo_gallery.dart';
import 'package:funet/features/home/presentation/widgets/home_publication_with_reactions.dart';
import 'package:funet/features/home/presentation/widgets/home_reaction_cluster.dart';

/// Carte publication Home → Explore (5 types FUNET).
class HomePublicationCard extends StatelessWidget {
  const HomePublicationCard({super.key, required this.post});

  final Publication post;

  @override
  Widget build(BuildContext context) {
    final reactions = PublicationReactions.forPublication(context, post);
    final layout = HomeExploreLayout.kindFor(post);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxWidth = HomeExploreLayout.maxFeedWidth(screenWidth);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: switch (layout) {
          HomeExploreLayoutKind.longVideo => _LongVideoLayout(
              post: post,
              reactions: reactions,
            ),
          HomeExploreLayoutKind.discovert => _DiscovertLayout(
              post: post,
              reactions: reactions,
            ),
          HomeExploreLayoutKind.fuWrite => _FuWriteLayout(
              post: post,
              reactions: reactions,
            ),
          HomeExploreLayoutKind.photo => _PhotoLayout(
              post: post,
              reactions: reactions,
            ),
          HomeExploreLayoutKind.photoFusion => _PhotoFusionLayout(
              post: post,
              reactions: reactions,
            ),
        },
      ),
    );
  }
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
  const _LongVideoLayout({required this.post, required this.reactions});

  final Publication post;
  final List<ReactionAction> reactions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeAuthorHeader(post: post),
        HomePublicationWithReactions(
          mediaAspectRatio: 16 / 9,
          reactions: reactions,
          media: FunetPressable(
            scale: FunetMotion.pressScale,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(FunetRadius.image),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(post.mediaUrl, fit: BoxFit.cover),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.45),
                        shape: BoxShape.circle,
                      ),
                      child: FunetIcon(
                        FunetSymbols.playCircle,
                        color: Colors.white.withOpacity(0.95),
                        size: 36,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _ViewsLabel(views: post.views),
      ],
    );
  }
}

class _DiscovertLayout extends StatelessWidget {
  const _DiscovertLayout({required this.post, required this.reactions});

  final Publication post;
  final List<ReactionAction> reactions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeAuthorHeader(post: post),
        HomePublicationWithReactions(
          mediaAspectRatio: 16 / 9,
          reactions: reactions,
          media: DiscovertContent(
            title: post.discovertTitle ?? 'Upcoming Event',
            caption: post.caption,
            mediaUrl: post.mediaUrl,
            eventTime: post.eventTime,
          ),
        ),
        _ViewsLabel(views: post.views),
      ],
    );
  }
}

class _FuWriteLayout extends StatelessWidget {
  const _FuWriteLayout({required this.post, required this.reactions});

  final Publication post;
  final List<ReactionAction> reactions;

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
    final isNarrow = MediaQuery.sizeOf(context).width < 480;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => ProfileNavigation.openPublication(context, post),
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
            SizedBox(width: isNarrow ? 6 : 10),
            HomeReactionCluster(
              actions: reactions,
              buttonSize: isNarrow ? 40 : 44,
              spacing: 10,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Divider(
          height: 1,
          thickness: 0.6,
          color: Colors.white.withOpacity(0.1),
        ),
      ],
    );
  }
}

class _PhotoLayout extends StatelessWidget {
  const _PhotoLayout({required this.post, required this.reactions});

  final Publication post;
  final List<ReactionAction> reactions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: HomeAuthorHeader(post: post),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final photoWidth =
                constraints.maxWidth * HomeExploreLayout.photoWidthFactor;
            return Center(
              child: SizedBox(
                width: photoWidth,
                child: AspectRatio(
                  aspectRatio: 4 / 5,
                  child: FunetPressable(
                    scale: FunetMotion.pressScale,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(FunetRadius.image),
                      child: Image.network(post.mediaUrl, fit: BoxFit.cover),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        HomeReactionCluster(
          actions: reactions,
          axis: Axis.horizontal,
          buttonSize: 46,
          spacing: 14,
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: _ViewsLabel(views: post.views),
        ),
      ],
    );
  }
}

class _PhotoFusionLayout extends StatelessWidget {
  const _PhotoFusionLayout({required this.post, required this.reactions});

  final Publication post;
  final List<ReactionAction> reactions;

  @override
  Widget build(BuildContext context) {
    final urls = HomeExploreLayout.galleryUrlsFor(post);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeAuthorHeader(post: post),
        HomePhotoGallery(
          imageUrls: urls,
          onOpen: () => ProfileNavigation.openPublication(context, post),
        ),
        const SizedBox(height: 12),
        Center(
          child: HomeReactionCluster(
            actions: reactions,
            axis: Axis.horizontal,
            buttonSize: 46,
            spacing: 14,
          ),
        ),
        _ViewsLabel(views: post.views),
      ],
    );
  }
}
