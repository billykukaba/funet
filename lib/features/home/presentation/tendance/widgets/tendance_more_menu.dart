import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/home/presentation/tendance/tendance_why_page.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_share_sheet.dart';

/// Menu Plus d’une tendance (contrôle utilisateur).
Future<void> showTendanceMoreMenu(
  BuildContext context, {
  required TendanceTopic topic,
  required VoidCallback onChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF121212),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _item(
                ctx,
                icon: FunetSymbols.add,
                label: 'Voir plus de ce sujet',
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tu verras davantage ce sujet'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
              _item(
                ctx,
                icon: FunetSymbols.close,
                label: 'Voir moins de ce sujet',
                onTap: () {
                  TendanceSessionStore.toggleCollapsed(topic.id);
                  Navigator.pop(ctx);
                  onChanged();
                },
              ),
              _item(
                ctx,
                icon: FunetSymbols.visibilityOff,
                label: 'Masquer cette tendance',
                onTap: () {
                  TendanceSessionStore.hide(topic.id);
                  Navigator.pop(ctx);
                  onChanged();
                },
              ),
              _item(
                ctx,
                icon: FunetSymbols.person,
                label: 'Ne plus recommander ce compte',
                onTap: () {
                  TendanceSessionStore.stopRecommending(topic.id);
                  Navigator.pop(ctx);
                  onChanged();
                },
              ),
              _item(
                ctx,
                icon: FunetSymbols.help,
                label: 'Pourquoi je vois ceci ?',
                onTap: () {
                  Navigator.pop(ctx);
                  TendanceWhyPage.open(context, topic);
                },
              ),
              _item(
                ctx,
                icon: FunetSymbols.share,
                label: 'Partager',
                onTap: () {
                  Navigator.pop(ctx);
                  showTendanceShareSheet(context, topic);
                },
              ),
              _item(
                ctx,
                icon: FunetSymbols.link,
                label: 'Copier le lien',
                onTap: () async {
                  await Clipboard.setData(
                    ClipboardData(
                        text: 'https://funet.app/tendance/${topic.id}'),
                  );
                  if (context.mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Lien copié'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              ),
              _item(
                ctx,
                icon: FunetSymbols.language,
                label: 'Traduire',
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content:
                          Text('Traduction — original toujours accessible'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
              _item(
                ctx,
                icon: FunetSymbols.shield,
                label: 'Signaler',
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Signalement envoyé (mock)'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _item(
  BuildContext context, {
  required IconData icon,
  required String label,
  required VoidCallback onTap,
}) {
  return ListTile(
    leading: FunetIcon(icon, color: FunetColorRoles.neutralIcon),
    title: Text(label),
    onTap: onTap,
  );
}
