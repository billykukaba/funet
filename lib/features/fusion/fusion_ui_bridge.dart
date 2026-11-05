import 'package:flutter/widgets.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/features/fusion/presentation/fusion_call_page.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';
import 'package:funet/features/fusion/presentation/fusion_summary_page.dart';
import 'package:funet/omni/agents/fusion/fusion_engine.dart';

/// Bridge live FUNET — ouvre Setup / Call / Summary (contrat [FusionFunetBridge]).
class FunetLiveFusionBridge implements FusionFunetBridge {
  FunetLiveFusionBridge({BuildContext? context}) : _context = context;

  BuildContext? _context;

  void attachContext(BuildContext context) => _context = context;

  BuildContext? get _ctx {
    final c = _context;
    if (c != null && c.mounted) return c;
    return null;
  }

  @override
  void openFusionSetup({String? joinCode}) {
    FunetRootNavigation.goFusion();
    final ctx = _ctx;
    if (ctx == null) return;
    FusionSetupPage.open(ctx, joinCode: joinCode);
  }

  @override
  void openFusionCall({String? title}) {
    FunetRootNavigation.goFusion();
    final ctx = _ctx;
    if (ctx == null) return;
    final local = FunetCurrentUserStore.instance.user.displayName;
    FusionCallPage.open(
      ctx,
      mode: FusionMode.video,
      participants: [local],
      title: title,
    );
  }

  @override
  void openFusionSummary({String? title}) {
    final ctx = _ctx;
    if (ctx == null) return;
    FusionSummaryPage.open(
      ctx,
      mode: FusionMode.video,
      participants: const ['Moi'],
      duration: const Duration(minutes: 12),
    );
  }
}
