import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_action_tile.dart';
import 'package:funet/core/widgets/funet_feedback.dart';
import 'package:funet/core/widgets/funet_premium_overlays.dart';
import 'package:funet/features/home/presentation/tendance/tendance_why_page.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_share_sheet.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';

/// Menu Plus d’une tendance (contrôle utilisateur).
Future<void> showTendanceMoreMenu(
  BuildContext context, {
  required TendanceTopic topic,
  required VoidCallback onChanged,
}) {
  return showFunetBottomSheet<void>(
    context: context,
    builder: (ctx) {
      return FunetBottomSheetShell(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const FunetSheetHeader(title: 'Options de tendance'),
                FunetActionTile(
                  icon: FunetSymbols.add,
                  label: 'Voir plus de ce sujet',
                  onTap: () {
                    Navigator.pop(ctx);
                    showFunetFeedback(
                      context,
                      message: 'Tu verras davantage ce sujet',
                    );
                  },
                ),
                FunetActionTile(
                  icon: FunetSymbols.close,
                  label: 'Voir moins de ce sujet',
                  onTap: () {
                    TendanceSessionStore.toggleCollapsed(topic.id);
                    Navigator.pop(ctx);
                    onChanged();
                  },
                ),
                FunetActionTile(
                  icon: FunetSymbols.visibilityOff,
                  label: 'Masquer cette tendance',
                  onTap: () {
                    TendanceSessionStore.hide(topic.id);
                    Navigator.pop(ctx);
                    onChanged();
                  },
                ),
                FunetActionTile(
                  icon: FunetSymbols.person,
                  label: 'Ne plus recommander ce compte',
                  onTap: () {
                    TendanceSessionStore.stopRecommending(topic.id);
                    Navigator.pop(ctx);
                    onChanged();
                  },
                ),
                FunetActionTile(
                  icon: FunetSymbols.help,
                  label: 'Pourquoi je vois ceci ?',
                  onTap: () {
                    Navigator.pop(ctx);
                    TendanceWhyPage.open(context, topic);
                  },
                ),
                FunetActionTile(
                  icon: FunetSymbols.share,
                  label: 'Partager',
                  onTap: () {
                    Navigator.pop(ctx);
                    showTendanceShareSheet(context, topic);
                  },
                ),
                FunetActionTile(
                  icon: FunetSymbols.link,
                  label: 'Copier le lien',
                  onTap: () async {
                    await Clipboard.setData(
                      ClipboardData(
                        text: 'https://funet.app/tendance/${topic.id}',
                      ),
                    );
                    if (context.mounted) {
                      Navigator.pop(ctx);
                      showFunetFeedback(
                        context,
                        message: 'Lien copié',
                        kind: FunetFeedbackKind.success,
                      );
                    }
                  },
                ),
                FunetActionTile(
                  icon: FunetSymbols.language,
                  label: 'Traduire',
                  onTap: () {
                    Navigator.pop(ctx);
                    showFunetFeedback(
                      context,
                      message:
                          'Traduction — original toujours accessible',
                    );
                  },
                ),
                FunetActionTile(
                  icon: FunetSymbols.shield,
                  label: 'Signaler',
                  destructive: true,
                  onTap: () {
                    Navigator.pop(ctx);
                    showFunetFeedback(
                      context,
                      message: 'Signalement envoyé (mock)',
                      kind: FunetFeedbackKind.success,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
