import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/icons/funet_icon_tokens.dart';
import 'package:funet/core/icons/funet_nav_icon.dart';
import 'package:funet/core/widgets/funet_nav_me_avatar.dart';
import 'package:funet/core/widgets/funet_navigation_item_visual.dart';

/// Barre principale : Accueil · Flow · Découvrir · Messages · Fusion · Moi.
///
/// Sans capsule — séparateur hairline bleu néon au-dessus des icônes libres.
class GlassMainNavigationBar extends StatelessWidget {
  const GlassMainNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const _destinations = <_GlassNavItem>[
    _GlassNavItem(
      symbol: Icons.home,
      label: 'Accueil',
      customHome: true,
    ),
    _GlassNavItem(
      symbol: FunetSymbols.flow,
      label: 'Flow',
      customFlow: true,
    ),
    _GlassNavItem(
      symbol: FunetSymbols.publicGlobe,
      label: 'Découvrir',
      customDiscover: true,
    ),
    _GlassNavItem(
      symbol: Icons.forum_rounded,
      label: 'Messages',
      customChat: true,
    ),
    _GlassNavItem(
      symbol: Icons.call_rounded,
      label: 'Fusion',
      customFusion: true,
    ),
    _GlassNavItem(
      symbol: FunetSymbols.me,
      label: 'Moi',
      customMe: true,
    ),
  ];

  /// Hauteur visuelle de la barre (ligne + icônes, hors SafeArea).
  static const double barContentHeight = 66;

  static const double _neonLineHeight = 1.5;
  static const double _iconRowHeight = 56;

  @override
  Widget build(BuildContext context) {
    final duration = FunetMotion.duration(context, FunetMotion.standard);
    final curve = FunetMotion.curve(context);

    return ColoredBox(
      color: FunetColorRoles.backgroundPrimary,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _NeonNavSeparator(),
          SizedBox(
            height: _iconRowHeight,
            child: Row(
              children: [
                for (var i = 0; i < _destinations.length; i++)
                  Expanded(
                    child: _GlassNavTab(
                      item: _destinations[i],
                      selected: i == selectedIndex,
                      onTap: () => onDestinationSelected(i),
                      iconSize: FunetIconTokens.navIconBox,
                      activeIconSize: FunetIconTokens.navIconBox,
                      labelSize: 10,
                      duration: duration,
                      curve: curve,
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

/// Ligne bleu néon fine — ne touche pas les bords (marges [FunetSpacing.xl]).
class _NeonNavSeparator extends StatelessWidget {
  const _NeonNavSeparator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: FunetSpacing.xl),
      child: Container(
        height: GlassMainNavigationBar._neonLineHeight,
        decoration: BoxDecoration(
          color: FunetColors.funetBlue,
          borderRadius: BorderRadius.circular(2),
          boxShadow: [
            BoxShadow(
              color: FunetColors.funetBlue.withValues(alpha: 0.45),
              blurRadius: 6,
              spreadRadius: 0,
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassNavItem {
  const _GlassNavItem({
    required this.symbol,
    required this.label,
    this.customHome = false,
    this.customFlow = false,
    this.customDiscover = false,
    this.customChat = false,
    this.customFusion = false,
    this.customMe = false,
  });

  final IconData symbol;
  final String label;
  final bool customHome;
  final bool customFlow;
  final bool customDiscover;
  final bool customChat;
  final bool customFusion;
  final bool customMe;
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
  });

  final _GlassNavItem item;
  final bool selected;
  final VoidCallback onTap;
  final double iconSize;
  final double activeIconSize;
  final double labelSize;
  final Duration duration;
  final Curve curve;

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
    final size = widget.iconSize;
    // Actif = inactif en taille (1.0). Seul le press réduit légèrement.
    final pressScale = _pressed ? 0.94 : 1.0;

    final Widget icon;
    if (widget.item.customHome) {
      icon = FunetNavIcon(
        kind: FunetNavIconKind.home,
        active: widget.selected,
        size: FunetIconTokens.navIconBox,
      );
    } else if (widget.item.customFlow) {
      icon = FunetNavIcon(
        kind: FunetNavIconKind.flow,
        active: widget.selected,
        size: FunetIconTokens.navIconBox,
      );
    } else if (widget.item.customDiscover) {
      icon = FunetNavIcon(
        kind: FunetNavIconKind.discover,
        active: widget.selected,
        size: FunetIconTokens.navIconBox,
      );
    } else if (widget.item.customChat) {
      icon = FunetNavIcon(
        kind: FunetNavIconKind.chat,
        active: widget.selected,
        size: FunetIconTokens.navIconBox,
      );
    } else if (widget.item.customFusion) {
      icon = FunetNavIcon(
        kind: FunetNavIconKind.fusion,
        active: widget.selected,
        size: FunetIconTokens.navIconBox,
      );
    } else if (widget.item.customMe) {
      icon = FunetNavMeAvatar(
        size: FunetIconTokens.navIconBox,
        selected: widget.selected,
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

    final switchedIcon = AnimatedSwitcher(
      duration: widget.duration,
      switchInCurve: widget.curve,
      child: KeyedSubtree(
        key: ValueKey('nav-${widget.item.label}-${widget.selected}'),
        child: icon,
      ),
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
          splashColor: FunetColorRoles.activeIndicator.withValues(alpha: 0.07),
          highlightColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 1),
            child: AnimatedScale(
              scale: FunetMotion.reduce(context) ? 1 : pressScale,
              duration: widget.duration,
              curve: widget.curve,
              child: Center(
                child: FunetNavigationItemVisual(
                  active: widget.selected,
                  label: widget.item.label,
                  icon: switchedIcon,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
