import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_premium_overlays.dart';
import 'package:funet/core/widgets/funet_pressable.dart';

enum FunetFeedbackKind { info, success, error, cancel }

/// Feedback toast FUNET — remplace progressivement les [SnackBar] Material.
void showFunetFeedback(
  BuildContext context, {
  required String message,
  FunetFeedbackKind kind = FunetFeedbackKind.info,
  Duration duration = const Duration(seconds: 3),
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.clearSnackBars();

  final Color accent;
  final IconData icon;
  switch (kind) {
    case FunetFeedbackKind.success:
      accent = FunetColorRoles.successState;
      icon = FunetSymbols.checkCircle;
    case FunetFeedbackKind.error:
      accent = FunetColorRoles.destructiveAction;
      icon = FunetSymbols.error;
    case FunetFeedbackKind.cancel:
      accent = FunetColorRoles.tertiaryText;
      icon = FunetSymbols.close;
    case FunetFeedbackKind.info:
      accent = FunetColorRoles.primaryAction;
      icon = FunetSymbols.help;
  }

  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      duration: duration,
      content: _FunetFeedbackBanner(
        message: message,
        accent: accent,
        icon: icon,
        actionLabel: actionLabel,
        onAction: onAction == null
            ? null
            : () {
                messenger.hideCurrentSnackBar();
                onAction();
              },
      ),
    ),
  );
}

class _FunetFeedbackBanner extends StatelessWidget {
  const _FunetFeedbackBanner({
    required this.message,
    required this.accent,
    required this.icon,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final Color accent;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: FunetColorRoles.surfaceElevated,
          borderRadius: BorderRadius.circular(FunetRadius.m),
          border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
          boxShadow: FunetShadows.medium,
        ),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 28,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            FunetIcon(icon, size: 20, color: accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: FunetTypography.bodyMedium(
                  color: FunetColorRoles.textPrimary,
                ),
              ),
            ),
            if (actionLabel != null && onAction != null)
              TextButton(
                onPressed: onAction,
                child: Text(
                  actionLabel!,
                  style: FunetTypography.labelMedium(
                    color: FunetColorRoles.primaryAction,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Coque dialog premium FUNET.
class FunetDialogShell extends StatelessWidget {
  const FunetDialogShell({
    super.key,
    required this.child,
    this.maxWidth = 400,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            decoration: BoxDecoration(
              color: FunetColorRoles.surfaceElevated,
              borderRadius: BorderRadius.circular(FunetRadius.l),
              border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
              boxShadow: FunetShadows.floating,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Confirmation / alerte premium.
Future<bool?> showFunetConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirmer',
  String cancelLabel = 'Annuler',
  bool destructive = false,
}) {
  return showFunetDialog<bool>(
    context: context,
    builder: (ctx) {
      return FunetDialogShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: FunetTypography.titleLarge()),
            const SizedBox(height: FunetSpacing.s),
            Text(
              message,
              style: FunetTypography.bodyMedium(
                color: FunetColorRoles.secondaryText,
              ),
            ),
            const SizedBox(height: FunetSpacing.l),
            Row(
              children: [
                Expanded(
                  child: FunetButton(
                    label: cancelLabel,
                    variant: FunetButtonVariant.outline,
                    onPressed: () => Navigator.of(ctx).pop(false),
                  ),
                ),
                const SizedBox(width: FunetSpacing.s),
                Expanded(
                  child: FunetButton(
                    label: confirmLabel,
                    variant: destructive
                        ? FunetButtonVariant.danger
                        : FunetButtonVariant.primary,
                    onPressed: () => Navigator.of(ctx).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

/// Chip / tag FUNET — info, filtre, état, action.
enum FunetChipKind { info, filter, state, action }

class FunetChip extends StatelessWidget {
  const FunetChip({
    super.key,
    required this.label,
    this.kind = FunetChipKind.info,
    this.selected = false,
    this.onTap,
    this.leading,
  });

  final String label;
  final FunetChipKind kind;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final Color border;
    switch (kind) {
      case FunetChipKind.filter:
        bg = selected
            ? FunetColorRoles.primaryAction.withOpacity(0.18)
            : FunetColorRoles.neutralSurface;
        fg = selected
            ? FunetColorRoles.primaryAction
            : FunetColorRoles.secondaryText;
        border = selected
            ? FunetColorRoles.primaryAction.withOpacity(0.45)
            : FunetColorRoles.neutralBorderSubtle;
      case FunetChipKind.state:
        bg = FunetColorRoles.neutralSurfaceStrong;
        fg = FunetColorRoles.textPrimary;
        border = FunetColorRoles.neutralBorderSubtle;
      case FunetChipKind.action:
        bg = FunetColorRoles.neutralSurface;
        fg = FunetColorRoles.textPrimary;
        border = FunetColorRoles.neutralBorder;
      case FunetChipKind.info:
        bg = FunetColorRoles.neutralSurface;
        fg = FunetColorRoles.secondaryText;
        border = FunetColorRoles.neutralBorderSubtle;
    }

    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(FunetRadius.s),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: FunetTypography.labelMedium(color: fg).copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return child;
    return FunetPressable(
      onTap: onTap,
      scale: FunetMotion.microPressScale,
      borderRadius: BorderRadius.circular(FunetRadius.s),
      child: child,
    );
  }
}
