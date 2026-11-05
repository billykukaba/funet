import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/home/presentation/fullscreen/abonner_fullscreen.dart';

/// Home top bar — accès Suivre (ouvre toujours [AbonnerFullscreen]).
///
/// Libellé Home = Suivre (comptes personnels). Les Chaînes utilisent
/// [FunetSocialRelationKind.channelSubscribe] sur [ChannelProfilePage].
class AbonnerTopButton extends StatefulWidget {
  const AbonnerTopButton({
    super.key,
    this.showLabel = true,
    this.iconSize = 26,
  });

  /// Sur petit écran, masquer le libellé pour éviter l’overflow.
  final bool showLabel;
  final double iconSize;

  @override
  State<AbonnerTopButton> createState() => _AbonnerTopButtonState();
}

class _AbonnerTopButtonState extends State<AbonnerTopButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Suivre',
      child: Tooltip(
        message: 'Suivre',
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: () => AbonnerFullscreen.open(context),
          child: AnimatedScale(
            scale: _pressed ? 0.92 : 1,
            duration: const Duration(milliseconds: 120),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FunetIcon(
                    FunetSymbols.person,
                    color: FunetColorRoles.neutralIcon,
                    size: widget.iconSize,
                  ),
                  if (widget.showLabel) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Suivre',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withOpacity(0.85),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
