import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_chat_nav_icon.dart';
import 'package:funet/core/widgets/funet_flow_nav_icon.dart';
import 'package:funet/core/widgets/funet_fusion_nav_icon.dart';
import 'package:funet/core/widgets/funet_home_nav_icon.dart';
import 'package:funet/core/widgets/funet_nav_me_avatar.dart';

/// Navigation principale FUNET — icônes libres, sans capsule.
///
/// Home · Flow · Découvrir · Chat · Fusion · Moi
/// Séparation contenu = ligne horizontale fine, limitée (pas bord à bord).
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

  static const _destinations = <_FunetNavItem>[
    _FunetNavItem(
      symbol: FunetSymbols.home,
      label: 'Home',
      kind: _NavIconKind.homeBrand,
    ),
    _FunetNavItem(
      symbol: FunetSymbols.flow,
      label: 'Flow',
      kind: _NavIconKind.flowBrand,
    ),
    _FunetNavItem(symbol: FunetSymbols.discover, label: 'Découvrir'),
    _FunetNavItem(
      symbol: FunetSymbols.chat,
      label: 'Chat',
      kind: _NavIconKind.chatBrand,
    ),
    _FunetNavItem(
      symbol: FunetSymbols.fusion,
      label: 'Fusion',
      kind: _NavIconKind.fusionBrand,
    ),
    _FunetNavItem(symbol: FunetSymbols.me, label: 'Moi'),
  ];

  @override
  Widget build(BuildContext context) {
    final duration = FunetMotion.duration(context, FunetMotion.medium);
    final curve = FunetMotion.curve(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final iconSize = maxW < 360 ? 20.0 : (maxW < 400 ? 21.0 : 22.0);
        final activeIconSize = iconSize * 1.28;
        final labelSize = maxW < 360 ? 10.0 : (maxW < 400 ? 10.5 : 11.0);
        // Ligne limitée — marges larges, jamais bord à bord.
        final lineInset = (maxW * 0.18).clamp(40.0, 112.0);
        final lineColor = Colors.white.withOpacity(0.16);

        return ColoredBox(
          color: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(lineInset, 0, lineInset, 0),
                child: SizedBox(
                  height: 1,
                  child: Center(
                    child: Container(
                      height: 0.7,
                      decoration: BoxDecoration(
                        color: lineColor,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  maxW < 360 ? 2.0 : 6.0,
                  0,
                  maxW < 360 ? 2.0 : 6.0,
                  6,
                ),
                child: SizedBox(
                  height: maxW < 360 ? 52.0 : 54.0,
                  child: Row(
                    children: [
                      for (var i = 0; i < _destinations.length; i++)
                        Expanded(
                          child: _FunetNavTab(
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
            ],
          ),
        );
      },
    );
  }
}

enum _NavIconKind { symbol, homeBrand, flowBrand, chatBrand, fusionBrand }

class _FunetNavItem {
  const _FunetNavItem({
    required this.symbol,
    required this.label,
    this.kind = _NavIconKind.symbol,
  });

  final IconData symbol;
  final String label;
  final _NavIconKind kind;
}

class _FunetNavTab extends StatefulWidget {
  const _FunetNavTab({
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

  final _FunetNavItem item;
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
  State<_FunetNavTab> createState() => _FunetNavTabState();
}

class _FunetNavTabState extends State<_FunetNavTab> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.selected
        ? FunetColorRoles.activeIndicator
        : FunetColorRoles.inactiveIconColor.withOpacity(0.72);
    final labelColor = widget.selected
        ? FunetColorRoles.activeIndicator
        : FunetColorRoles.inactiveIndicator.withOpacity(0.65);
    final size = widget.selected ? widget.activeIconSize : widget.iconSize;
    final pressScale = _pressed ? 0.94 : 1.0;
    final reduce = FunetMotion.reduce(context);

    final Widget icon;
    if (widget.isMeTab) {
      icon = FunetNavMeAvatar(
        size: size,
        selected: widget.selected,
      );
    } else if (widget.item.kind == _NavIconKind.homeBrand) {
      icon = FunetHomeNavIcon(
        size: size * 1.15,
        color: color,
        selected: widget.selected,
      );
    } else if (widget.item.kind == _NavIconKind.flowBrand) {
      icon = FunetFlowNavIcon(
        size: size * 1.15,
        color: color,
        selected: widget.selected,
      );
    } else if (widget.item.kind == _NavIconKind.chatBrand) {
      icon = FunetChatNavIcon(
        size: size * 1.1,
        color: color,
        selected: widget.selected,
      );
    } else if (widget.item.kind == _NavIconKind.fusionBrand) {
      icon = FunetFusionNavIcon(
        size: size * 1.2,
        color: color,
        selected: widget.selected,
      );
    } else {
      icon = FunetIcon(
        widget.item.symbol,
        filled: widget.selected,
        selected: widget.selected,
        weight: widget.selected ? 600 : 480,
        size: size,
        color: color,
      );
    }

    final badgedIcon = Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: widget.activeIconSize + 2,
          height: widget.activeIconSize + 2,
          child: Center(
            child: AnimatedOpacity(
              duration: widget.duration,
              curve: widget.curve,
              opacity: widget.selected ? 1.0 : 0.82,
              child: AnimatedScale(
                scale: reduce ? 1.0 : (widget.selected ? 1.06 : 1.0),
                duration: widget.duration,
                curve: widget.curve,
                child: icon,
              ),
            ),
          ),
        ),
        if (widget.showBadge && !widget.selected)
          Positioned(
            right: 2,
            top: 2,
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
          splashColor: FunetColorRoles.activeIndicator.withOpacity(0.06),
          highlightColor: Colors.transparent,
          overlayColor: WidgetStateProperty.all(Colors.transparent),
          child: AnimatedScale(
            scale: reduce ? 1 : pressScale,
            duration: FunetMotion.duration(context, FunetMotion.fast),
            curve: widget.curve,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                badgedIcon,
                const SizedBox(height: 3),
                AnimatedDefaultTextStyle(
                  duration: widget.duration,
                  curve: widget.curve,
                  style: TextStyle(
                    fontSize: widget.selected
                        ? widget.labelSize + 0.5
                        : widget.labelSize,
                    fontWeight:
                        widget.selected ? FontWeight.w700 : FontWeight.w500,
                    color: labelColor,
                    height: 1.05,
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
    );
  }
}
