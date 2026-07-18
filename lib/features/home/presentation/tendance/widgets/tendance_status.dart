import 'package:flutter/material.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_skeleton.dart';

enum TendanceLoadState { loading, ready, offline, error, expired }

/// Vue d’état Tendance (skeleton / hors ligne / erreur / expiré).
class TendanceStatusView extends StatelessWidget {
  const TendanceStatusView({
    super.key,
    required this.state,
    this.onRetry,
  });

  final TendanceLoadState state;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case TendanceLoadState.loading:
        return const TendanceSkeleton();
      case TendanceLoadState.ready:
        return const SizedBox.shrink();
      case TendanceLoadState.offline:
        return TendanceStatusPanel.offline(onAction: onRetry);
      case TendanceLoadState.error:
        return TendanceStatusPanel.error(onAction: onRetry);
      case TendanceLoadState.expired:
        return TendanceStatusPanel.expired(onAction: onRetry);
    }
  }
}
