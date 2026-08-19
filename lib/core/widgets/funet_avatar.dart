import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/user/funet_current_user_store.dart';

/// Tailles d'avatar FUNET (+ ~8–10 % vs anciennes valeurs).
abstract final class FunetAvatarSizes {
  static const double xs = 22; // stories rail
  static const double s = 36; // comments / chat bubble
  static const double m = 40; // publications / author
  static const double l = 48; // chat list / suggestions
  static const double xl = 56; // classement
  static const double profile = 92; // cover header mid
  static const double nav = 22; // onglet « Moi »
}

/// Avatar circulaire FUNET — micro-interaction au survol / press.
///
/// Si [userId] correspond à l’utilisateur connecté, la photo suit
/// [FunetCurrentUserStore] (sync live sans redémarrage).
class FunetAvatar extends StatefulWidget {
  const FunetAvatar({
    super.key,
    this.imageUrl,
    this.userId,
    this.size = FunetAvatarSizes.m,
    this.borderColor,
    this.borderWidth = 0,
    this.onTap,
    this.interactive,
    this.semanticLabel,
    this.heroTag,
  });

  final String? imageUrl;

  /// Quand égal à l’id connecté → photo live du store.
  final String? userId;
  final double size;
  final Color? borderColor;
  final double borderWidth;
  final VoidCallback? onTap;

  /// Survol / press. Défaut : actif si [onTap] est fourni.
  final bool? interactive;

  final String? semanticLabel;

  /// Optional Hero tag for shared-element transitions.
  final Object? heroTag;

  @override
  State<FunetAvatar> createState() => _FunetAvatarState();
}

class _FunetAvatarState extends State<FunetAvatar> {
  var _hovered = false;
  var _pressed = false;

  bool get _interactive => widget.interactive ?? widget.onTap != null;

  bool get _isCurrentUser =>
      FunetCurrentUserStore.instance.isCurrentUserId(widget.userId);

  double get _scale {
    if (!_interactive) return 1;
    if (_pressed) return 0.97;
    if (_hovered) return 1.03;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    if (_isCurrentUser) {
      return ListenableBuilder(
        listenable: FunetCurrentUserStore.instance,
        builder: (context, _) => _buildShell(context),
      );
    }
    return _buildShell(context);
  }

  Widget _buildShell(BuildContext context) {
    final store = FunetCurrentUserStore.instance;
    final duration = FunetMotion.duration(
      context,
      const Duration(milliseconds: 220),
    );
    final curve = FunetMotion.curve(context);

    final Uint8List? localBytes =
        _isCurrentUser ? store.localAvatarBytes : null;
    final url = _isCurrentUser
        ? (store.hasProfilePicture ? store.profilePictureUrl : null)
        : widget.imageUrl;
    final hasLocal = localBytes != null && localBytes.isNotEmpty;
    final hasUrl = !hasLocal && url != null && url.isNotEmpty && !url.startsWith('local://');
    final epoch = _isCurrentUser ? store.avatarEpoch : 0;

    Widget avatar = AnimatedContainer(
      duration: duration,
      curve: curve,
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: FunetColorRoles.neutralSurface,
        border: widget.borderWidth > 0
            ? Border.all(
                color: widget.borderColor ?? FunetColorRoles.neutralBorder,
                width: widget.borderWidth,
              )
            : null,
        boxShadow: _interactive && _hovered && !FunetMotion.reduce(context)
            ? FunetShadows.low
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: curve,
        switchOutCurve: FunetMotion.exitCurve,
        child: KeyedSubtree(
          key: ValueKey('avatar-$epoch-${hasLocal ? 'local' : url ?? 'empty'}'),
          child: hasLocal
              ? Image.memory(
                  localBytes!,
                  fit: BoxFit.cover,
                  width: widget.size,
                  height: widget.size,
                  gaplessPlayback: true,
                  errorBuilder: (_, __, ___) => _placeholder(),
                )
              : hasUrl
                  ? Image.network(
                      url!,
                      fit: BoxFit.cover,
                      width: widget.size,
                      height: widget.size,
                      // Cache haute densité pour éviter le flou.
                      cacheWidth:
                          (widget.size * MediaQuery.devicePixelRatioOf(context))
                              .round()
                              .clamp(64, 512),
                      filterQuality: FilterQuality.medium,
                      gaplessPlayback: true,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
        ),
      ),
    );

    avatar = AnimatedScale(
      scale: _scale,
      duration: duration,
      curve: curve,
      child: avatar,
    );

    if (_interactive) {
      avatar = MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() {
          _hovered = false;
          _pressed = false;
        }),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: avatar,
        ),
      );
    }

    Widget result = Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel ?? 'Avatar',
      child: avatar,
    );
    final tag = widget.heroTag;
    if (tag != null) {
      result = Hero(tag: tag, child: result);
    }
    return result;
  }

  Widget _placeholder() {
    final radius = widget.size / 2;
    return Center(
      child: FunetIcon(
        FunetSymbols.person,
        size: radius * 0.95,
        color: Colors.white.withOpacity(0.45),
        weight: 500,
      ),
    );
  }
}

/// Alias explicite — avatar avec interactions forçées.
class FunetInteractiveAvatar extends FunetAvatar {
  const FunetInteractiveAvatar({
    super.key,
    super.imageUrl,
    super.userId,
    super.size,
    super.borderColor,
    super.borderWidth,
    super.onTap,
    super.semanticLabel,
    super.heroTag,
  }) : super(interactive: true);
}
