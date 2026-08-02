import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/features/publish/models/publish_type.dart';

enum FunetComposerAction {
  photo,
  video,
  fuwrite,
  audio,
  live,
  fusion,
  location,
  emoji,
  event,
  more,
  jarvis,
}

extension FunetComposerActionX on FunetComposerAction {
  String get label => switch (this) {
        FunetComposerAction.photo => 'Photo',
        FunetComposerAction.video => 'Vidéo',
        FunetComposerAction.fuwrite => 'Fuwrite',
        FunetComposerAction.audio => 'Audio',
        FunetComposerAction.live => 'Live',
        FunetComposerAction.fusion => 'Fusion',
        FunetComposerAction.location => 'Localisation',
        FunetComposerAction.emoji => 'Emoji',
        FunetComposerAction.event => 'Événement',
        FunetComposerAction.more => 'Plus',
        FunetComposerAction.jarvis => 'Jarvis',
      };

  IconData get icon => switch (this) {
        FunetComposerAction.photo => FunetSymbols.photo,
        FunetComposerAction.video => FunetSymbols.videocam,
        FunetComposerAction.fuwrite => FunetSymbols.textFields,
        FunetComposerAction.audio => FunetSymbols.mic,
        FunetComposerAction.live => FunetSymbols.sensors,
        FunetComposerAction.fusion => FunetSymbols.fusion,
        FunetComposerAction.location => FunetSymbols.locationOn,
        FunetComposerAction.emoji => FunetSymbols.mood,
        FunetComposerAction.event => FunetSymbols.event,
        FunetComposerAction.more => FunetSymbols.add,
        FunetComposerAction.jarvis => FunetSymbols.graphicEq,
      };

  PublishType? get publishType => switch (this) {
        FunetComposerAction.photo => PublishType.photo,
        FunetComposerAction.video => PublishType.video,
        FunetComposerAction.fuwrite => PublishType.fuText,
        FunetComposerAction.event => PublishType.eventAnnouncement,
        FunetComposerAction.live => PublishType.liveAnnouncement,
        _ => null,
      };
}

/// Bouton d’action du compositeur (44×44 min).
class FunetComposerActionButton extends StatelessWidget {
  const FunetComposerActionButton({
    super.key,
    required this.action,
    required this.onPressed,
    this.active = false,
  });

  final FunetComposerAction action;
  final VoidCallback onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color =
        active ? FunetColorRoles.activeIndicator : FunetColorRoles.neutralIcon;

    return Semantics(
      button: true,
      label: action.label,
      child: Tooltip(
        message: action.label,
        child: FunetPressable(
          onTap: onPressed,
          scale: 0.92,
          child: AnimatedContainer(
            duration: FunetMotion.duration(context, FunetMotion.fast),
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  active ? FunetColorRoles.brandAccentSoft : Colors.transparent,
            ),
            child: FunetIcon(action.icon, size: 22, color: color, weight: 500),
          ),
        ),
      ),
    );
  }
}

/// Barre d’actions responsive (mobile = principales + Plus).
class FunetComposerActionBar extends StatelessWidget {
  const FunetComposerActionBar({
    super.key,
    required this.onAction,
    this.activeType,
    this.showJarvis = true,
  });

  final ValueChanged<FunetComposerAction> onAction;
  final PublishType? activeType;
  final bool showJarvis;

  static const _mobilePrimary = <FunetComposerAction>[
    FunetComposerAction.photo,
    FunetComposerAction.video,
    FunetComposerAction.fuwrite,
    FunetComposerAction.audio,
    FunetComposerAction.more,
  ];

  static const _desktopActions = <FunetComposerAction>[
    FunetComposerAction.photo,
    FunetComposerAction.video,
    FunetComposerAction.fuwrite,
    FunetComposerAction.audio,
    FunetComposerAction.live,
    FunetComposerAction.fusion,
    FunetComposerAction.location,
    FunetComposerAction.emoji,
    FunetComposerAction.event,
    FunetComposerAction.more,
  ];

  bool _isActive(FunetComposerAction a) {
    final t = a.publishType;
    return t != null && t == activeType;
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final actions = w >= 600 ? _desktopActions : _mobilePrimary;

    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final a in actions)
                  FunetComposerActionButton(
                    action: a,
                    active: _isActive(a),
                    onPressed: () => onAction(a),
                  ),
              ],
            ),
          ),
        ),
        if (showJarvis)
          FunetComposerActionButton(
            action: FunetComposerAction.jarvis,
            onPressed: () => onAction(FunetComposerAction.jarvis),
          ),
      ],
    );
  }
}

/// Chip compacte (visibilité / réponses).
class FunetComposerChip extends StatelessWidget {
  const FunetComposerChip({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return FunetPressable(
      onTap: onTap,
      scale: 0.97,
      borderRadius: FunetRadius.buttonBorder,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: FunetColorRoles.neutralSurface,
          borderRadius: FunetRadius.buttonBorder,
          border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FunetIcon(
              icon,
              size: 16,
              color: active
                  ? FunetColorRoles.activeIndicator
                  : FunetColorRoles.neutralIcon,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: active
                      ? FunetColorRoles.activeIndicator
                      : FunetColorRoles.secondaryText,
                ),
              ),
            ),
            const SizedBox(width: 2),
            const FunetIcon(
              FunetSymbols.chevronRight,
              size: 14,
              color: FunetColorRoles.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
