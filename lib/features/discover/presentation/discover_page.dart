import 'package:flutter/material.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/settings/data/discover_settings_data.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/features/discover/discover_ui_bridge.dart';
import 'package:funet/features/home/presentation/fullscreen/classement_fullscreen.dart';
import 'package:funet/features/home/presentation/tendance/tendance_nav.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_publication_card.dart';

/// Découvrir = Tendances FUNET (flux de publications mock locales).
///
/// Source : [TendanceMockData.publications] — pas de collecte tierce.
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    attachFunetDiscoverBridge(context);
  }

  @override
  void dispose() {
    detachFunetDiscoverBridge();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 400;
    final pubs = TendanceMockData.publications;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FunetBackgroundLayer(
        scope: FunetBackgroundScope.home,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 4 : 8,
                  4,
                  compact ? 8 : 12,
                  4,
                ),
                child: Row(
                  children: [
                    const FunetBackButton(),
                    Expanded(
                      child: _DiscoverSearchField(
                        onTap: () => FunetInteractions.openSearch(
                          context,
                          scope: FunetSearchScope.explore,
                          hint: 'Rechercher dans Découvrir…',
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Classement',
                      onPressed: () => ClassementFullscreen.open(context),
                      icon: const FunetIcon(
                        FunetSymbols.leaderboard,
                        color: FunetColorRoles.neutralIcon,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Paramètres',
                      onPressed: () => openDiscoverSettings(context),
                      icon: const FunetIcon(
                        FunetSymbols.settings,
                        color: FunetColorRoles.neutralIcon,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: pubs.isEmpty
                    ? Center(
                        child: Text(
                          'Aucune tendance pour le moment',
                          style: TextStyle(
                            color: FunetColorRoles.secondaryText,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: FunetSpacing.xl),
                        itemCount: pubs.length,
                        itemBuilder: (context, index) {
                          final p = pubs[index];
                          final topic =
                              TendanceMockData.topicById(p.topicId);
                          return TendancePublicationCard(
                            publication: p,
                            topicRank: topic?.rank ?? index + 1,
                            onTap: () {
                              if (topic == null) return;
                              if (p.type == TendancePublicationType.video ||
                                  p.type == TendancePublicationType.live) {
                                TendanceNav.openImmersive(context, topic);
                              } else {
                                TendanceNav.openDetail(context, topic);
                              }
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiscoverSearchField extends StatelessWidget {
  const _DiscoverSearchField({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          height: 40,
          decoration: BoxDecoration(
            color: FunetSurfaces.translucent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: FunetSurfaces.hairline),
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              const FunetIcon(
                FunetSymbols.search,
                size: 18,
                color: FunetColorRoles.inactiveIconColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Rechercher…',
                  style: FunetTypography.bodyMedium(
                    color: FunetColorRoles.secondaryText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
