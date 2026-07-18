import 'package:flutter/material.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/features/home/presentation/tendance/tendance_nav.dart';

class TendanceHistoryPage extends StatefulWidget {
  const TendanceHistoryPage({super.key});

  static void open(BuildContext context) {
    openFunetFullscreen(context, const TendanceHistoryPage());
  }

  @override
  State<TendanceHistoryPage> createState() => _TendanceHistoryPageState();
}

class _TendanceHistoryPageState extends State<TendanceHistoryPage> {
  @override
  Widget build(BuildContext context) {
    final items = List<TendanceHistoryEntry>.from(TendanceSessionStore.history);
    return FunetFullscreenScaffold(
      title: 'Historique',
      subtitle: 'Consultées · enregistrées',
      actions: [
        IconButton(
          tooltip: 'Effacer',
          onPressed: () {
            setState(() => TendanceSessionStore.history.clear());
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Historique effacé'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          icon: FunetIcon(
            FunetSymbols.close,
            color: FunetColorRoles.neutralIcon,
          ),
        ),
      ],
      body: items.isEmpty
          ? Center(
              child: Text(
                'Aucune tendance consultée',
                style: TextStyle(color: FunetColorRoles.secondaryText),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(FunetSpacing.l),
              itemCount: items.length,
              separatorBuilder: (_, __) => Divider(
                color: FunetColorRoles.neutralBorderSubtle,
                height: 1,
              ),
              itemBuilder: (context, i) {
                final e = items[i];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    e.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    e.viewedLabel + (e.saved ? ' · Enregistrée' : ''),
                    style: TextStyle(color: FunetColorRoles.secondaryText),
                  ),
                  trailing: IconButton(
                    tooltip: e.saved ? 'Retirer' : 'Enregistrer',
                    onPressed: () {
                      TendanceSessionStore.toggleSaved(e.topicId);
                      setState(() {});
                    },
                    icon: FunetIcon(
                      FunetSymbols.bookmark,
                      filled: e.saved,
                      color: e.saved
                          ? FunetColorRoles.premiumState
                          : FunetColorRoles.neutralIcon,
                    ),
                  ),
                  onTap: () {
                    final topic = TendanceMockData.topicById(e.topicId);
                    if (topic != null) TendanceNav.openDetail(context, topic);
                  },
                );
              },
            ),
    );
  }
}
