import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_appearance.dart';
import 'package:funet/core/widgets/funet_online_ring.dart';

/// Avatar sous le statut Home — **uniquement** présence ONLINE (vert).
///
/// Le contour BLUE → NEON appartient à la carte statut
/// ([FunetOnlinePresenceCard]), pas au profil.
class FunetStoryStatusAvatar extends StatelessWidget {
  const FunetStoryStatusAvatar({
    super.key,
    required this.size,
    required this.child,
    required this.hasStory,
    required this.isOnline,
    this.storyStroke = 2.25,
    this.storyGap = 4.5,
    this.storySeen = false,
    this.storyActive = false,
  });

  final double size;
  final Widget child;

  /// Conservé pour compat API — le ring story n’entoure plus le profil.
  final bool hasStory;
  final bool isOnline;

  /// Ignorés ici (appliqués au cadre du statut).
  final double storyStroke;
  final double storyGap;
  final bool storySeen;
  final bool storyActive;

  double get outerSize => outerExtent(size, hasStory: false);

  /// Étendue externe du profil (sans anneau story — vert reste dans [size]).
  static double outerExtent(
    double avatarSize, {
    bool hasStory = false,
    double storyStroke = 2.25,
    double storyGap = 4.5,
  }) {
    // hasStory n’ajoute plus de padding : BLUE/NEON = carte statut uniquement.
    return avatarSize;
  }

  @override
  Widget build(BuildContext context) {
    // Hors ligne : profil neutre (ni vert, ni bleu, ni glow).
    // En ligne : anneau VERT uniquement ([FunetOnlineRing]).
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(
                FunetAppearance.instance.isDark ? 0.28 : 0.10,
              ),
              blurRadius: 5,
              offset: const Offset(0, 1),
              spreadRadius: -1,
            ),
          ],
        ),
        child: FunetOnlineRing(
          size: size,
          online: isOnline,
          strokeWidth: 2.05,
          child: child,
        ),
      ),
    );
  }
}
