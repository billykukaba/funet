import 'package:flutter/material.dart';
import 'package:funet/core/data/home_mock_data.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';

class ClassementFullscreen {
  const ClassementFullscreen._();

  static void open(BuildContext context) {
    openFunetFullscreen(context, const ClassementEmbeddedView(asRoute: true));
  }
}

/// Contenu Classement — embarqué sous la barre Home, ou en route fullscreen.
class ClassementEmbeddedView extends StatefulWidget {
  const ClassementEmbeddedView({super.key, this.asRoute = false});

  final bool asRoute;

  @override
  State<ClassementEmbeddedView> createState() => _ClassementEmbeddedViewState();
}

class _ClassementEmbeddedViewState extends State<ClassementEmbeddedView> {
  RankingScope? _scope;

  @override
  Widget build(BuildContext context) {
    if (_scope == null) {
      final body = ListView(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 24),
        children: [
          for (final scope in HomeMockData.rankingScopes)
            FunetCategoryTile(
              icon: FunetSymbols.emojiEvents,
              label: HomeMockData.rankingScopeLabel(scope),
              onTap: () => setState(() => _scope = scope),
            ),
        ],
      );

      if (!widget.asRoute) return body;

      return FunetFullscreenScaffold(
        title: 'Classement',
        subtitle: 'Quel classement voulez-vous consulter ?',
        actions: [
          IconButton(
            onPressed: () => FunetInteractions.openSearch(
              context,
              scope: FunetSearchScope.ranking,
              hint: 'Rechercher un créateur…',
            ),
            icon: FunetIcon(
              FunetSymbols.search,
              color: FunetColors.cyan.withOpacity(0.95),
            ),
          ),
        ],
        body: body,
      );
    }

    final entries = HomeMockData.rankingFor(_scope!);
    final list = ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: entries.length,
      itemBuilder: (_, i) => _RankingRow(entry: entries[i]),
    );

    if (!widget.asRoute) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => setState(() => _scope = null),
                  icon: FunetIcon(
                    FunetSymbols.arrowBack,
                    color: FunetColors.cyan.withOpacity(0.95),
                  ),
                ),
                Expanded(
                  child: Text(
                    HomeMockData.rankingScopeLabel(_scope!),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: list),
        ],
      );
    }

    return FunetFullscreenScaffold(
      title: HomeMockData.rankingScopeLabel(_scope!),
      subtitle: 'Classé par likes totaux',
      onBack: () => setState(() => _scope = null),
      actions: [
        IconButton(
          onPressed: () => FunetInteractions.openSearch(
            context,
            scope: FunetSearchScope.ranking,
            hint: 'Rechercher un créateur…',
          ),
          icon: FunetIcon(
            FunetSymbols.search,
            color: FunetColors.cyan.withOpacity(0.95),
          ),
        ),
      ],
      body: list,
    );
  }
}

class _RankingRow extends StatelessWidget {
  const _RankingRow({required this.entry});

  final RankingEntry entry;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => ProfileNavigation.openRanking(context, entry),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                child: Text(
                  '#${entry.rank}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: FunetColors.cyan.withOpacity(0.95),
                  ),
                ),
              ),
              CircleAvatar(
                radius: 24,
                backgroundImage: NetworkImage(entry.avatarUrl),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  entry.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  formatLikesCount(entry.likes),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: FunetColors.cyan.withOpacity(0.9),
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
