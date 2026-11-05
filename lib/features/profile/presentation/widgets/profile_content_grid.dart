import 'package:flutter/material.dart';
import 'package:funet/core/models/profile_content_item.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';

/// Compact 3-column grid — Explore-inspired, slightly smaller cards.
class ProfileContentGrid extends StatelessWidget {
  const ProfileContentGrid({
    super.key,
    required this.items,
    this.crossAxisCount = 3,
    this.emptyMessage = 'Aucun contenu pour le moment.',
  });

  final List<ProfileContentItem> items;
  final int crossAxisCount;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            emptyMessage,
            key: const Key('profile-content-empty'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: FunetColorRoles.tertiaryText),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 7,
        mainAxisSpacing: 7,
        childAspectRatio: 3 / 4.2,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => _ProfileGridCard(item: items[i]),
    );
  }
}

class _ProfileGridCard extends StatelessWidget {
  const _ProfileGridCard({required this.item});

  final ProfileContentItem item;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(item.imageUrl, fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withOpacity(0.82),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Positioned(
            left: 6,
            right: 6,
            bottom: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.typeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: FunetColorRoles.onPrimaryAction,
                  ),
                ),
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.detailLabel ??
                      '${formatLikesCount(item.likes)} · ${formatLikesCount(item.views)} vues',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.white.withOpacity(0.72),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
