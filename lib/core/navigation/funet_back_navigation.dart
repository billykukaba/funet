import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_call_action_icons.dart';

/// Lets tab pages return to Home when there is no route to pop.
class FunetRootScope extends InheritedWidget {
  const FunetRootScope({
    super.key,
    required this.currentIndex,
    required this.selectTab,
    required super.child,
  });

  final int currentIndex;
  final ValueChanged<int> selectTab;

  static FunetRootScope? maybeOf(BuildContext context) {
    return context.getInheritedWidgetOfExactType<FunetRootScope>();
  }

  void goHome() => selectTab(0);

  @override
  bool updateShouldNotify(FunetRootScope oldWidget) {
    return oldWidget.currentIndex != currentIndex;
  }
}

/// Fallback when back is pressed from a pushed route (outside [FunetRootScope]).
abstract final class FunetRootNavigation {
  static void Function(int index)? _selectTab;

  static void register(void Function(int index) selectTab) {
    _selectTab = selectTab;
  }

  static void unregister() {
    _selectTab = null;
  }

  static void goHome() => _selectTab?.call(0);

  static void goFlow() => _selectTab?.call(1);

  static void goDiscover() => _selectTab?.call(2);

  static void goChat() => _selectTab?.call(3);

  static void goFusion() => _selectTab?.call(4);

  static void goMe() => _selectTab?.call(5);
}

/// Unified back: pop route if possible, otherwise go to Home tab.
abstract final class FunetBackNavigation {
  static void pop(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    FunetRootScope.maybeOf(context)?.goHome();
    FunetRootNavigation.goHome();
  }
}

/// Flèche retour FUNET — toujours dans une capsule circulaire noire.
class FunetBackButton extends StatelessWidget {
  const FunetBackButton({
    super.key,
    this.color,
    this.onPressed,
    this.size = 36,
  });

  /// Conservé pour compat API — la capsule utilise une icône blanche.
  final Color? color;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return FunetCircleActionButton(
      icon: FunetSymbols.arrowBack,
      size: size,
      tooltip: 'Retour',
      filled: false,
      onPressed: () {
        if (onPressed != null) {
          onPressed!();
          return;
        }
        FunetBackNavigation.pop(context);
      },
    );
  }
}

/// Icon back control matching existing FUNET fullscreen headers.
class FunetBackIconButton extends StatelessWidget {
  const FunetBackIconButton({
    super.key,
    this.color,
    this.onPressed,
    this.size = 36,
  });

  /// Conservé pour compat API — capsule noire / icône blanche.
  final Color? color;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return FunetCircleActionButton(
      icon: FunetSymbols.arrowBack,
      size: size,
      tooltip: 'Retour',
      filled: false,
      onPressed: () {
        if (onPressed != null) {
          onPressed!();
          return;
        }
        FunetBackNavigation.pop(context);
      },
    );
  }
}
