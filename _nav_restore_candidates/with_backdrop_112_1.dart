import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_glass_tokens.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_nav_me_avatar.dart';
import 'package:funet/core/widgets/funet_x_message_icon.dart';

/// Barre principale : Home · Flow · Découvrir · Chat · Fusion · Moi.
///
/// État actif = icône + label bleus uniquement (aucun cercle / capsule).
/// Icônes via [FunetSymbols] + glyph Chat FUNET (bulle brandée).
class GlassMainNavigationBar extends StatelessWidget {
  const GlassMainNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.badgeForIndex,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  /// Point rouge discret si true pour l’index d’onglet.
  final bool Function(int index)? badgeForIndex;

  static const _destinations = <_GlassNavItem>[
    _GlassNavItem(symbol: FunetSymbols.home, label: 'Home'),
    _GlassNavItem(symbol: FunetSymbols.flow, label: 'Flow'),
    _GlassNavItem(symbol: FunetSymbols.discover, label: 'Découvrir'),
    _GlassNavItem(
      symbol: FunetSymbols.chat,
      label: 'Chat',
      kind: _NavIconKind.chatBrand,
    ),
    _GlassNavItem(symbol: FunetSymbols.fusion, label: 'Fusion'),
    _GlassNavItem(symbol: FunetSymbols.me, label: 'Moi'),
  ];

  @override
  Widget build(BuildContext context) {
    final duration = FunetMotion.duration(context, FunetMotion.standard);
    final curve = FunetMotion.curve(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final glassFill = isDark
        ? Colors.white.withOpacity(FunetGlassTokens.fillOpacity)
        : Colors.black.withOpacity(0.045);
    final glassBorder = FunetGlassTokens.border;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final padH = maxW < 360 ? 4.0 : (maxW < 400 ? 6.0 : 10.0);
        final barHeight = maxW < 360 ? 48.0 : (maxW < 600 ? 46.0 : 48.0);
        final iconSize = maxW < 360 ? 19.0 : (maxW < 400 ? 20.0 : 21.0);
        final activeIconSize = iconSize + 1.0;
        // Labels lisibles — plus de 9 px trop denses.
        final labelSize = maxW < 360 ? 10.5 : (maxW < 400 ? 11.0 : 11.5);

        return Padding(
          padding: EdgeInsets.fromLTRB(padH, 2, padH, 4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(FunetGlassTokens.radiusNav),
              boxShadow: FunetShadows.low,
            ),
            child: ClipRRect(
              borderRadius:
                  BorderRadius.circular(FunetGlassTokens.radiusNav),
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: FunetGlassTokens.blurStandard,
                  sigmaY: FunetGlassTokens.blurStandard,
                ),
                child: Container(
                  height: barHeight,
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(FunetGlassTokens.radiusNav),
                    color: glassFill,
                    border: Border.all(color: glassBorder, width: 1),
                  ),
                  child: Row(
                    children: [
                      for (var i = 0; i < _destinations.length; i++)
                        Expanded(
                          child: _GlassNavTab(
                            item: _destinations[i],
                            selected: i == selectedIndex,
                            onTap: () => onDestinationSelected(i),
                            iconSize: iconSize,
                            activeIconSize: activeIconSize,
                            labelSize: labelSize,
                            duration: duration,
                            curve: curve,
                            isMeTab: i == 5,
                            showBadge: badgeForIndex?.call(i) ?? false,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

enum _NavIconKind { symbol, chatBrand }

class _GlassNavItem {
  const _GlassNavItem({
    required this.symbol,
    required this.label,
    this.kind = _NavIconKind.symbol,
  });

  final IconData symbol;
  final String label;
  final _NavIconKind kind;
}

class _GlassNavTab extends StatefulWidget {
  const _GlassNavTab({
    required this.item,
    required this.selected,
    required this.onTap,
    required this.iconSize,
    required this.activeIconSize,
    required this.labelSize,
    required this.duration,
    required this.curve,
    this.isMeTab = false,
    this.showBadge = false,
  });

  final _GlassNavItem item;
  final bool selected;
  final VoidCallback onTap;
  final double iconSize;
  final double activeIconSize;
  final double labelSize;
  final Duration duration;
  final Curve curve;
  final bool isMeTab;
  final bool showBadge;

  @override
  State<_GlassNavTab> createState() => _GlassNavTabState();
}

class _GlassNavTabState extends State<_GlassNavTab> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.selected
        ? FunetColorRoles.activeIndicator
        : FunetColorRoles.inactiveIconColor;
    final labelColor = widget.selected
        ? FunetColorRoles.activeIndicator
        : FunetColorRoles.inactiveIndicator;
    final size = widget.selected ? widget.activeIconSize : widget.iconSize;
    final pressScale = _pressed ? 0.94 : (widget.selected ? 1.03 : 1.0);

    final Widget icon;
    if (widget.isMeTab) {
      icon = FunetNavMeAvatar(
        size: size,
        selected: widget.selected,
      );
    } else if (widget.item.kind == _NavIconKind.chatBrand) {
      icon = FunetXMessageGlyph(
        size: size,
        color: color,
        strokeWidth: size * 0.078,
      );
    } else {
      icon = FunetIcon(
        widget.item.symbol,
        filled: widget.selected,
        selected: widget.selected,
        weight: widget.selected ? 600 : 500,
        size: size,
        color: color,
      );
    }

    final badgedIcon = Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        icon,
        if (widget.showBadge && !widget.selected)
          Positioned(
            right: -1,
            top: -1,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: FunetColorRoles.liveState,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.black.withOpacity(0.35),
                  width: 1,
                ),
              ),
            ),
          ),
      ],
    );

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.item.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          splashColor: FunetColorRoles.activeIndicator.withOpacity(0.07),
          highlightColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 1),
            child: AnimatedScale(
              scale: FunetMotion.reduce(context) ? 1 : pressScale,
              duration: widget.duration,
              curve: widget.curve,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedSwitcher(
                    duration: widget.duration,
                    switchInCurve: widget.curve,
                    child: KeyedSubtree(
                      key: ValueKey(
                        'nav-${widget.item.label}-${widget.selected}-${widget.showBadge}',
                      ),
                      child: badgedIcon,
                    ),
                  ),
                  const SizedBox(height: 1),
                  AnimatedDefaultTextStyle(
                    duration: widget.duration,
                    curve: widget.curve,
                    style: FunetTypography.navLabel(
                      color: labelColor,
                      weight: widget.selected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      fontSize: widget.labelSize,
                    ),
                    child: Text(
                      widget.item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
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
