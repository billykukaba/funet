import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_online_ring.dart';

/// Carte contact Chat — avatar rond dominant, nom + pays.
///
/// Style vertical sobre (pas la carte Status 5:7).
class FunetOnlineContactCard extends StatefulWidget {
  const FunetOnlineContactCard({
    super.key,
    required this.name,
    required this.onTap,
    this.profileUrl,
    this.country = '',
    this.isOnline = false,
    this.isAi = false,
    this.width = 92,
    this.semanticHint,
  });

  final String name;
  final String? profileUrl;
  final String country;
  final bool isOnline;
  final bool isAi;
  final double width;
  final VoidCallback onTap;
  final String? semanticHint;

  @override
  State<FunetOnlineContactCard> createState() => _FunetOnlineContactCardState();
}

class _FunetOnlineContactCardState extends State<FunetOnlineContactCard> {
  var _hovered = false;
  var _pressed = false;

  double get _avatarSize => (widget.width * 0.68).clamp(52.0, 76.0);

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    final duration = FunetMotion.duration(context, FunetMotion.press);
    final scale = _pressed
        ? FunetMotion.pressScale
        : (_hovered && !reduce ? 1.015 : 1.0);
    final onlineLabel = widget.isOnline ? 'en ligne' : 'hors ligne';
    final label = widget.isAi
        ? 'Jarvis IA, $onlineLabel'
        : '${widget.name}, ${widget.country}, $onlineLabel';

    return Semantics(
      button: true,
      label: '$label. ${widget.semanticHint ?? 'Ouvrir'}',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: reduce ? 1 : scale,
            duration: duration,
            curve: FunetMotion.curve(context),
            child: SizedBox(
              width: widget.width,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: duration,
                    curve: FunetMotion.curve(context),
                    width: widget.width,
                    padding: EdgeInsets.fromLTRB(
                      8,
                      12,
                      8,
                      widget.country.isEmpty ? 12 : 10,
                    ),
                    decoration: BoxDecoration(
                      color: FunetSurfaces.pearlGlass,
                      borderRadius: BorderRadius.circular(FunetRadius.s),
                      border: Border.all(color: FunetSurfaces.pearlBorder),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(
                            _hovered && !_pressed ? 0.28 : 0.18,
                          ),
                          blurRadius: _hovered && !_pressed ? 14 : 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        FunetOnlineRing(
                          size: _avatarSize,
                          online: widget.isOnline,
                          strokeWidth: 2.4,
                          child: widget.isAi
                              ? ColoredBox(
                                  color: const Color(0xFF0A2A4A),
                                  child: Center(
                                    child: FunetIcon(
                                      FunetSymbols.autoAwesome,
                                      size: _avatarSize * 0.42,
                                      color: FunetColors.funetBlue,
                                      filled: true,
                                    ),
                                  ),
                                )
                              : _Avatar(
                                  url: widget.profileUrl,
                                  name: widget.name,
                                  size: _avatarSize,
                                ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.name,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FunetTypography.labelMedium().copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: FunetColors.white.withOpacity(0.94),
                          ),
                        ),
                        if (widget.country.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            widget.country,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: FunetTypography.labelSmall(
                              color: FunetColorRoles.tertiaryText,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.name,
    required this.size,
    this.url,
  });

  final String? url;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (url != null && url!.isNotEmpty) {
      return Image.network(
        url!,
        fit: BoxFit.cover,
        width: size,
        height: size,
        cacheWidth: (size * 2).round().clamp(96, 180),
        errorBuilder: (_, __, ___) => _Initials(name: name, size: size),
      );
    }
    return _Initials(name: name, size: size);
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';
    return ColoredBox(
      color: const Color(0xFF1A2430),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            color: FunetColors.white,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.36,
          ),
        ),
      ),
    );
  }
}
