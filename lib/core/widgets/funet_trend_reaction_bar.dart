import 'package:flutter/material.dart';
import 'package:funet/core/integrity/integrity_repository.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/core/widgets/like_reaction_button.dart';

/// Quatre réactions horizontales Tendance : Like · Commenter · Partager · Favori.
///
/// Les compteurs affichés restent des labels d’UI. Si [contentId] est fourni,
/// l’intention Like passe par [LocalIntegrityRepository] (pas de setLikesCount).
class FunetTrendReactionBar extends StatefulWidget {
  const FunetTrendReactionBar({
    super.key,
    this.likeCount = 0,
    this.commentCount = 0,
    this.shareCount = 0,
    this.favoriteCount = 0,
    this.onLike,
    this.onComment,
    this.onShare,
    this.onFavorite,
    this.contentId,
    this.userId = 'local-user',
  });

  final int likeCount;
  final int commentCount;
  final int shareCount;
  final int favoriteCount;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final VoidCallback? onFavorite;
  final String? contentId;
  final String userId;

  @override
  State<FunetTrendReactionBar> createState() => _FunetTrendReactionBarState();
}

class _FunetTrendReactionBarState extends State<FunetTrendReactionBar> {
  var _liked = false;
  var _favorited = false;
  late int _likes;
  late int _favorites;

  @override
  void initState() {
    super.initState();
    _likes = widget.likeCount;
    _favorites = widget.favoriteCount;
    final id = widget.contentId;
    if (id != null) {
      _liked = LocalIntegrityRepository.instance.isLikedBy(widget.userId, id);
    }
  }

  String _compact(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)} M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)} k';
    return '$n';
  }

  void _syncLikeCount() {
    final id = widget.contentId;
    if (id != null) {
      final liked =
          LocalIntegrityRepository.instance.isLikedBy(widget.userId, id);
      setState(() {
        _liked = liked;
        _likes = widget.likeCount + (liked ? 1 : 0);
      });
    } else {
      setState(() {
        _liked = !_liked;
        _likes += _liked ? 1 : -1;
      });
    }
    widget.onLike?.call();
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 390;

    return Semantics(
      label: 'Réactions de la publication',
      child: LayoutBuilder(
        builder: (context, constraints) {
          return FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _LikeChip(
                  contentId: widget.contentId,
                  userId: widget.userId,
                  label:
                      narrow ? _compact(_likes) : 'J’aime ${_compact(_likes)}',
                  onLiked: _syncLikeCount,
                ),
                const SizedBox(width: 4),
                _ReactionChip(
                  icon: FunetSymbols.chat,
                  label: narrow
                      ? _compact(widget.commentCount)
                      : 'Commenter ${_compact(widget.commentCount)}',
                  color: FunetColorRoles.neutralIcon,
                  semanticLabel: 'Commenter',
                  onTap: widget.onComment,
                ),
                const SizedBox(width: 4),
                _ReactionChip(
                  icon: FunetSymbols.share,
                  label: narrow
                      ? _compact(widget.shareCount)
                      : 'Partager ${_compact(widget.shareCount)}',
                  color: FunetColorRoles.neutralIcon,
                  semanticLabel: 'Partager',
                  onTap: widget.onShare,
                ),
                const SizedBox(width: 4),
                _ReactionChip(
                  icon:
                      _favorited ? FunetSymbols.star : FunetSymbols.starBorder,
                  label: narrow
                      ? _compact(_favorites)
                      : 'Favori ${_compact(_favorites)}',
                  color: _favorited
                      ? FunetColorRoles.favoriteState
                      : FunetColorRoles.neutralIcon,
                  semanticLabel: 'Favori',
                  onTap: () {
                    setState(() {
                      _favorited = !_favorited;
                      _favorites += _favorited ? 1 : -1;
                    });
                    widget.onFavorite?.call();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LikeChip extends StatelessWidget {
  const _LikeChip({
    required this.label,
    required this.onLiked,
    this.contentId,
    this.userId = 'local-user',
  });

  final String label;
  final VoidCallback onLiked;
  final String? contentId;
  final String userId;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'J’aime $label',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              LikeReactionButton(
                size: 28,
                compact: true,
                contentId: contentId,
                userId: userId,
                inactiveColor: FunetColorRoles.reactionIcon,
                onLiked: onLiked,
              ),
              const SizedBox(width: 2),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: FunetColorRoles.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReactionChip extends StatelessWidget {
  const _ReactionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.semanticLabel,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$semanticLabel $label',
      child: FunetPressable(
        onTap: onTap,
        scale: FunetMotion.microPressScale,
        child: AnimatedContainer(
          duration: FunetMotion.duration(context, FunetMotion.fast),
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FunetIcon(icon, size: 20, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: FunetColorRoles.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
