import 'package:flutter/material.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_empty_state.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/features/home/presentation/tendance/tendance_nav.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_publication_card.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_sparkline.dart';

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
          tooltip: 'Plus',
          onPressed: () => TendanceNav.showMore(
            context,
            topic,
            onChanged: () => setState(() {}),
          ),
          icon: FunetIcon(
            FunetSymbols.moreHoriz,
            color: FunetColorRoles.neutralIcon,
          ),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 32),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
          if (topic.isUnverified || topic.isSensitive)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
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
                  fontSize: 13,
                  color: FunetColorRoles.onSurface.withOpacity(0.9),
                ),
              ),
            ),
          if (topic.mediaUrl != null)
            ClipRRect(
              borderRadius: FunetRadius.postBorder,
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(topic.mediaUrl!, fit: BoxFit.cover),
              ),
            ),
          const SizedBox(height: 14),
          Text(
            topic.summary,
            style: const TextStyle(fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 8),
          Text(
            topic.context,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.35,
              color: FunetColorRoles.secondaryText,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                topic.volumeLabel,
                style: TextStyle(color: FunetColorRoles.secondaryText),
              ),
              Text(
                TendanceMockData.categoryLabel(topic.category),
                style: TextStyle(color: FunetColorRoles.tertiaryText),
              ),
              if (topic.locationHint != null)
                Text(
                  topic.locationHint!,
                  style: TextStyle(color: FunetColorRoles.tertiaryText),
                ),
              if (topic.sparkline.isNotEmpty)
                TendanceSparkline(values: topic.sparkline),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Langues : ${topic.languages.join(' · ')}',
            style: TextStyle(
              fontSize: 12.5,
              color: FunetColorRoles.tertiaryText,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FunetButton(
                label: _following ? 'Suivi' : 'Suivre',
                compact: true,
                variant: _following
                    ? FunetButtonVariant.outline
                    : FunetButtonVariant.secondary,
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
              ),
              FunetButton(
                label: 'Résumer avec Omni',
                compact: true,
                variant: FunetButtonVariant.outline,
                onPressed: () => TendanceNav.showOmniSummary(context, topic),
              ),
              FunetButton(
                label: 'Partager',
                compact: true,
                variant: FunetButtonVariant.outline,
                onPressed: () => TendanceNav.showShare(context, topic),
              ),
              if (immersive.isNotEmpty)
                FunetButton(
                  label: 'Mode immersif',
                  compact: true,
                  variant: FunetButtonVariant.outline,
                  onPressed: () => TendanceNav.openImmersive(context, topic),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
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
                  style: TextStyle(
                    fontSize: 12,
                    color: FunetColorRoles.secondaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView.separated(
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
                  side: BorderSide(color: FunetColorRoles.neutralBorderSubtle),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
              ],
            ),
          ),
          if (pubs.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: FunetEmptyState.publications(compact: true),
            )
          else
            for (final p in pubs)
              TendancePublicationCard(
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
              ),
        ],
      ),
    );
  }
}
