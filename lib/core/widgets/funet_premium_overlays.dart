import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_shadows.dart';

/// Bottom sheet premium — fondu + glide via animation Material.
Future<T?> showFunetBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool useRootNavigator = false,
  Color? barrierColor,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    isScrollControlled: isScrollControlled,
    backgroundColor: Colors.transparent,
    barrierColor: barrierColor ?? Colors.black.withOpacity(0.55),
    builder: builder,
  );
}

/// Dialog premium avec fondu + scale discret (FunetMotion).
Future<T?> showFunetDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final reduce = FunetMotion.reduce(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withOpacity(0.55),
    transitionDuration: reduce ? Duration.zero : FunetMotion.medium,
    pageBuilder: (ctx, animation, secondary) => builder(ctx),
    transitionBuilder: (ctx, animation, secondary, child) {
      if (reduce) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: FunetMotion.standardCurve,
        reverseCurve: FunetMotion.accelerate,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Coque visuelle de bottom sheet (surface neutre, ombre floating).
class FunetBottomSheetShell extends StatelessWidget {
  const FunetBottomSheetShell({
    super.key,
    required this.child,
    this.maxHeightFactor = 0.88,
  });

  final Widget child;
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom + keyboard),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor,
          ),
          decoration: BoxDecoration(
            color: FunetColors.background.withOpacity(0.96),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
            boxShadow: FunetShadows.floating,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Menu contextuel / popup premium (surface + ombre medium).
class FunetPopupMenu<T> extends StatelessWidget {
  const FunetPopupMenu({
    super.key,
    required this.itemBuilder,
    required this.onSelected,
    this.child,
    this.tooltip,
    this.offset = const Offset(0, 8),
  });

  final PopupMenuItemBuilder<T> itemBuilder;
  final ValueChanged<T> onSelected;
  final Widget? child;
  final String? tooltip;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      tooltip: tooltip,
      offset: offset,
      onSelected: onSelected,
      itemBuilder: itemBuilder,
      color: FunetColorRoles.surfaceElevated,
      elevation: 8,
      shadowColor: Colors.black.withOpacity(0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FunetRadius.m),
        side: const BorderSide(color: FunetColorRoles.neutralBorderSubtle),
      ),
      child: child,
    );
  }
}
