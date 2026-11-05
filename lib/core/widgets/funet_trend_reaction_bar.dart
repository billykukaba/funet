import 'package:flutter/material.dart';
import 'package:funet/core/integrity/integrity_repository.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_reaction_system.dart';

/// Barre Tendances / Découvrir — délègue au système commun
/// ([FunetTendanceReactionRow] : Like · Comment · Share · Download, sans cercle).
class FunetTrendReactionBar extends StatefulWidget {
  const FunetTrendReactionBar({
    super.key,
    this.likeCount = 0,
    this.commentCount = 0,
    this.shareCount = 0,
    this.downloadCount = 0,
    @Deprecated('Remplacé par downloadCount — ordre officiel FUNET')
    this.favoriteCount = 0,
    this.onLike,
    this.onComment,
    this.onShare,
    this.onDownload,
    @Deprecated('Remplacé par onDownload')
    this.onFavorite,
    this.contentId,
    this.userId = 'local-user',
  });

  final int likeCount;
  final int commentCount;
  final int shareCount;
  final int downloadCount;
  final int favoriteCount;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final VoidCallback? onDownload;
  final VoidCallback? onFavorite;
  final String? contentId;
  final String userId;

  @override
  State<FunetTrendReactionBar> createState() => _FunetTrendReactionBarState();
}

class _FunetTrendReactionBarState extends State<FunetTrendReactionBar> {
  var _liked = false;
  late int _likes;

  @override
  void initState() {
    super.initState();
    _likes = widget.likeCount;
    final id = widget.contentId;
    if (id != null) {
      _liked = LocalIntegrityRepository.instance.isLikedBy(widget.userId, id);
    }
  }

  String _compact(int n) {
    if (n >= 1000000) return '${_unit(n / 1000000)} M';
    if (n >= 1000) return '${_unit(n / 1000)} K';
    return '$n';
  }

  String _unit(double n) {
    final text = n.toStringAsFixed(1).replaceAll('.', ',');
    return text.endsWith(',0') ? text.substring(0, text.length - 2) : text;
  }

  Future<void> _toggleLike() async {
    final contentId = widget.contentId;
    if (contentId != null) {
      final nextLiked = !_liked;
      final result = await LocalIntegrityRepository.instance.intendLike(
        userId: widget.userId,
        contentId: contentId,
        like: nextLiked,
      );
      if (!mounted) return;
      if (!result.accepted) return;
      setState(() {
        _liked = LocalIntegrityRepository.instance
            .isLikedBy(widget.userId, contentId);
        final base = widget.likeCount;
        final delta = _liked ? 1 : 0;
        _likes = base + delta;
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
    final downloads = widget.downloadCount > 0
        ? widget.downloadCount
        : widget.favoriteCount;

    return Semantics(
      label: 'Réactions de la publication',
      child: FunetTendanceReactionRow(
        likes: _compact(_likes),
        comments: _compact(widget.commentCount),
        shares: _compact(widget.shareCount),
        downloads: _compact(downloads),
        liked: _liked,
        iconSize: FunetIconSizes.normal,
        onLike: _toggleLike,
        onComment: widget.onComment,
        onShare: widget.onShare,
        onDownload: widget.onDownload ?? widget.onFavorite,
      ),
    );
  }
}
