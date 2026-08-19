import 'package:flutter/material.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_empty_state.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/features/home/presentation/tendance/tendance_nav.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_publication_card.dart';

/// Détail Tendance — ouverture **directe** sur les publications.
///
/// Pas de bloc intermédiaire (média / résumé / actions) avant le fil.
/// AppBar + filtres + publications uniquement. Actions secondaires en AppBar.
class TendanceDetailPage extends StatefulWidget {
  const TendanceDetailPage({super.key, required this.topic});

  final TendanceTopic topic;

  static void open(BuildContext context, TendanceTopic topic) {
    TendanceSessionStore.recordView(topic);
    openFunetFullscreen(context, TendanceDetailPage(topic: topic));
  }

  @override
  State<TendanceDetailPage> createState() => _TendanceDetailPageState();
}

class _TendanceDetailPageState extends State<TendanceDetailPage> {
  TendanceDetailFilter _filter = TendanceDetailFilter.popular;
  bool _hideReasons = false;
  late bool _following;

  TendanceTopic get topic => widget.topic;

  @override
  void initState() {
    super.initState();
    _following = TendanceSessionStore.isFollowed(topic.id);
  }

  @override
  Widget build(BuildContext context) {
    final pubs = TendanceMockData.publicationsFor(topic.id, filter: _filter);
    final immersive = TendanceMockData.immersiveFor(topic.id);

    return FunetFullscreenScaffold(
      title: topic.title,
      subtitle: 'Tendance #${topic.rank}',
      actions: [
        IconButton(
          tooltip: _following ? 'Ne plus suivre' : 'Suivre',
          onPressed: () {
            TendanceSessionStore.toggleFollow(topic.id);
            setState(() => _following = !_following);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  _following
                      ? 'Tendance suivie · alertes configurables'
                      : 'Tendance non suivie',
                ),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          icon: FunetIcon(
            FunetSymbols.bookmark,
            color: _following
                ? FunetColorRoles.onSurface
                : FunetColorRoles.neutralIcon,
          ),
        ),
        IconButton(
          tooltip: 'Résumer avec Jarvis',
          onPressed: () => TendanceNav.showJarvisSummary(context, topic),
          icon: const FunetIcon(
            FunetSymbols.autoAwesome,
            color: FunetColorRoles.neutralIcon,
          ),
        ),
        IconButton(
          tooltip: 'Partager',
          onPressed: () => TendanceNav.showShare(context, topic),
          icon: const FunetIcon(
            FunetSymbols.share,
            color: FunetColorRoles.neutralIcon,
          ),
        ),
        if (immersive.isNotEmpty)
          IconButton(
            tooltip: 'Mode immersif',
            onPressed: () => TendanceNav.openImmersive(context, topic),
            icon: const FunetIcon(
              FunetSymbols.playCircle,
              color: FunetColorRoles.neutralIcon,
            ),
          ),
        IconButton(
          tooltip: 'Plus',
          onPressed: () => TendanceNav.showMore(
            context,
            topic,
            onChanged: () => setState(() {}),
          ),
          icon: const FunetIcon(
            FunetSymbols.moreHoriz,
            color: FunetColorRoles.neutralIcon,
          ),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (topic.isUnverified || topic.isSensitive)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: FunetColorRoles.warningState.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: FunetColorRoles.warningState.withOpacity(0.35),
                  ),
                ),
                child: Text(
                  topic.isSensitive
                      ? 'Contenu sensible — vérifie les sources avant de partager.'
                      : 'Informations non vérifiées présentes dans cette tendance.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: FunetColorRoles.onSurface.withOpacity(0.9),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 0),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Publications',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _hideReasons = !_hideReasons),
                  child: Text(
                    _hideReasons ? 'Afficher raisons' : 'Masquer raisons',
                    style: const TextStyle(
                      fontSize: 12,
                      color: FunetColorRoles.secondaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: TendanceDetailFilter.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final f = TendanceDetailFilter.values[i];
                final selected = f == _filter;
                return ChoiceChip(
                  label: Text(TendanceMockData.detailFilterLabel(f)),
                  selected: selected,
                  onSelected: (_) => setState(() => _filter = f),
                  selectedColor: FunetColorRoles.neutralSurfaceStrong,
                  backgroundColor: FunetColorRoles.neutralSurface,
                  labelStyle: TextStyle(
                    color: selected
                        ? FunetColorRoles.onSurface
                        : FunetColorRoles.secondaryText,
                    fontSize: 13,
                  ),
                  side: const BorderSide(
                    color: FunetColorRoles.neutralBorderSubtle,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: pubs.isEmpty
                ? const FunetEmptyState.publications(compact: true)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    itemCount: pubs.length,
                    itemBuilder: (context, i) {
                      final p = pubs[i];
                      return TendancePublicationCard(
                        publication: p,
                        topicRank: topic.rank,
                        hideReason: _hideReasons,
                        onTap: () {
                          if (p.type == TendancePublicationType.video ||
                              p.type == TendancePublicationType.live) {
                            TendanceNav.openImmersive(context, topic);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(p.caption),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
