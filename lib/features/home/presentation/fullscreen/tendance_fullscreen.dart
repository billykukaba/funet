import 'package:flutter/material.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/settings/data/discover_settings_data.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_empty_state.dart';
import 'package:funet/core/widgets/funet_follow_controls.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/features/home/presentation/tendance/tendance_nav.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_language_groups.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_quality_banner.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_refresh_banner.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_sparkline.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_status.dart';

/// Tendance — page dédiée (différente d’Explore).
class TendanceFullscreen {
  const TendanceFullscreen._();

  static void open(BuildContext context) {
    openFunetFullscreen(context, const TendanceEmbeddedView(asRoute: true));
  }
}

/// Contenu Tendance — embarqué sous la barre Home, Découvrir, ou en route fullscreen.
class TendanceEmbeddedView extends StatefulWidget {
  const TendanceEmbeddedView({
    super.key,
    this.asRoute = false,
    this.showPageTitle = true,
  });

  final bool asRoute;

  /// Masqué quand Découvrir affiche déjà sa propre barre (← recherche ⚙).
  final bool showPageTitle;

  @override
  State<TendanceEmbeddedView> createState() => _TendanceEmbeddedViewState();
}

class _TendanceEmbeddedViewState extends State<TendanceEmbeddedView> {
  TendancePeriod _period = TendancePeriod.now;
  TendanceGeoScope _geo = TendanceGeoScope.world;
  TendanceCategory _category = TendanceCategory.all;
  bool _listMode = true;
  TendanceLoadState _loadState = TendanceLoadState.ready;
  int _pendingNew = TendanceMockData.pendingNewCount;
  late final ScrollController _scrollController;
  final Set<String> _followedCreators = {};

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _loadState = TendanceLoadState.loading;
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _loadState = TendanceLoadState.ready);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _refreshInPlace() {
    final offset =
        _scrollController.hasClients ? _scrollController.offset : 0.0;
    setState(() {
      _pendingNew = 0;
      _loadState = TendanceLoadState.ready;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(offset.clamp(
          0.0,
          _scrollController.position.maxScrollExtent,
        ));
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tendances actualisées'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loadState != TendanceLoadState.ready) {
      final status = TendanceStatusView(
        state: _loadState,
        onRetry: () => setState(() => _loadState = TendanceLoadState.ready),
      );
      if (!widget.asRoute) return status;
      return FunetFullscreenScaffold(
        title: 'Tendance',
        subtitle: 'Découvrir ce qui progresse',
        body: status,
      );
    }

    final topics = TendanceMockData.filteredTopics(
      category: _category,
      period: _period,
      geo: _geo,
    );
    final listTopics =
        topics.length > 1 ? topics.sublist(1) : const <TendanceTopic>[];

    final body = CustomScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildHeader()),
        SliverToBoxAdapter(
          child: TendanceRefreshBanner(
            count: _pendingNew,
            onRefresh: _refreshInPlace,
            onDismiss: () => setState(() => _pendingNew = 0),
          ),
        ),
        SliverToBoxAdapter(child: _buildFilters()),
        SliverToBoxAdapter(child: _buildCategories()),
        if (topics.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: FunetEmptyState.publications(compact: true),
          )
        else ...[
          if (topics.first.isSensitive || topics.first.isUnverified)
            SliverToBoxAdapter(
              child: TendanceQualityBanner(topic: topics.first),
            ),
          SliverToBoxAdapter(child: _HeroTrendCard(topic: topics.first)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                FunetSpacing.l,
                FunetSpacing.l,
                FunetSpacing.l,
                FunetSpacing.s,
              ),
              child: Row(
        children: [
                  const Expanded(
                    child: Text(
                      'Sujets en tendance',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  _ModeToggle(
                    listMode: _listMode,
                    onChanged: (v) => setState(() => _listMode = v),
                  ),
                ],
              ),
            ),
          ),
          if (_listMode)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _TopicRow(
                  topic: listTopics[i],
                  onChanged: () => setState(() {}),
                ),
                childCount: listTopics.length,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: FunetSpacing.l),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.85,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) => _TopicVisualCard(topic: topics[i]),
                  childCount: topics.length,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: TendanceLanguageGroups()),
          const SliverToBoxAdapter(
            child: _SectionTitle('Créateurs en progression'),
          ),
          SliverToBoxAdapter(
            child: _CreatorsRail(
              followed: _followedCreators,
              onToggleFollow: (username) {
                setState(() {
                  if (_followedCreators.contains(username)) {
                    _followedCreators.remove(username);
                  } else {
                    _followedCreators.add(username);
                  }
                });
              },
            ),
          ),
          const SliverToBoxAdapter(
            child: _SectionTitle('En direct maintenant'),
          ),
          const SliverToBoxAdapter(child: _LivesRail()),
          const SliverToBoxAdapter(child: _SectionTitle('À venir')),
          const SliverToBoxAdapter(child: _EventsRail()),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
        ],
      );

      if (!widget.asRoute) return body;

      return FunetFullscreenScaffold(
        title: 'Tendance',
      subtitle: 'Découvrir ce qui progresse',
        actions: [
          IconButton(
          tooltip: 'Historique',
          onPressed: () => TendanceNav.openHistory(context),
          icon: FunetIcon(
            FunetSymbols.history,
            color: FunetColorRoles.neutralIcon,
          ),
        ),
        IconButton(
          tooltip: 'Rechercher',
            onPressed: () => FunetInteractions.openSearch(
              context,
              scope: FunetSearchScope.explore,
              hint: 'Rechercher une tendance…',
            ),
            icon: FunetIcon(
              FunetSymbols.search,
            color: FunetColorRoles.neutralIcon,
          ),
          ),
        ],
        body: body,
      );
    }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        FunetSpacing.l,
        FunetSpacing.s,
        FunetSpacing.l,
        FunetSpacing.s,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!widget.asRoute && widget.showPageTitle)
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Tendance',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Historique',
                  onPressed: () => TendanceNav.openHistory(context),
                  icon: FunetIcon(
                    FunetSymbols.history,
                    color: FunetColorRoles.neutralIcon,
                  ),
                ),
              ],
            ),
          if (!widget.asRoute && !widget.showPageTitle)
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: 'Historique',
                onPressed: () => TendanceNav.openHistory(context),
                icon: FunetIcon(
                  FunetSymbols.history,
                  color: FunetColorRoles.neutralIcon,
                ),
              ),
            ),
          const SizedBox(height: 4),
          Text(
            'Mise à jour il y a 2 min',
            style: TextStyle(
              fontSize: 12,
              color: FunetColorRoles.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        FunetSpacing.l,
        0,
        FunetSpacing.l,
        FunetSpacing.s,
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _FilterChip(
            label: TendanceMockData.geoLabel(_geo),
            icon: FunetSymbols.publicGlobe,
            onTap: _pickGeo,
          ),
          _FilterChip(
            label: TendanceMockData.periodLabel(_period),
            icon: FunetSymbols.schedule,
            onTap: _pickPeriod,
          ),
          _FilterChip(
            label: 'Préférences',
            icon: FunetSymbols.tune,
            onTap: () => openDiscoverSettings(context),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: FunetSpacing.l),
        itemCount: TendanceCategory.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final cat = TendanceCategory.values[i];
          final selected = cat == _category;
          return FunetPressable(
            onTap: () => setState(() => _category = cat),
            scale: 0.96,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? FunetColorRoles.neutralSurfaceStrong
                    : FunetColorRoles.neutralSurface,
                borderRadius: BorderRadius.circular(FunetRadius.capsule),
                border: Border.all(
                  color: selected
                      ? FunetColorRoles.neutralBorder
                      : FunetColorRoles.neutralBorderSubtle,
                ),
              ),
              child: Text(
                TendanceMockData.categoryLabel(cat),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? FunetColorRoles.onSurface
                      : FunetColorRoles.secondaryText,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickPeriod() async {
    final next = await showModalBottomSheet<TendancePeriod>(
      context: context,
      backgroundColor: const Color(0xFF121212),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _PickerSheet<TendancePeriod>(
        title: 'Période',
        values: TendancePeriod.values,
        selected: _period,
        labelOf: TendanceMockData.periodLabel,
      ),
    );
    if (next != null && mounted) setState(() => _period = next);
  }

  Future<void> _pickGeo() async {
    final next = await showModalBottomSheet<TendanceGeoScope>(
      context: context,
      backgroundColor: const Color(0xFF121212),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _PickerSheet<TendanceGeoScope>(
        title: 'Portée',
        values: TendanceGeoScope.values,
        selected: _geo,
        labelOf: TendanceMockData.geoLabel,
      ),
    );
    if (next != null && mounted) setState(() => _geo = next);
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FunetPressable(
      onTap: onTap,
      scale: 0.97,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: FunetColorRoles.neutralSurface,
          borderRadius: BorderRadius.circular(FunetRadius.capsule),
          border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FunetIcon(icon, size: 16, color: FunetColorRoles.neutralIcon),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 2),
            FunetIcon(
              FunetSymbols.chevronRight,
              size: 14,
              color: FunetColorRoles.tertiaryText,
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.listMode, required this.onChanged});

  final bool listMode;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Mode liste',
          onPressed: () => onChanged(true),
          icon: FunetIcon(
            FunetSymbols.dynamicFeed,
            size: 20,
            color: listMode
                ? FunetColorRoles.onSurface
                : FunetColorRoles.tertiaryText,
          ),
        ),
        IconButton(
          tooltip: 'Mode visuel',
          onPressed: () => onChanged(false),
          icon: FunetIcon(
            FunetSymbols.gridView,
            size: 20,
            color: !listMode
                ? FunetColorRoles.onSurface
                : FunetColorRoles.tertiaryText,
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        FunetSpacing.l,
        FunetSpacing.xl,
        FunetSpacing.l,
        FunetSpacing.m,
      ),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    );
  }
}

class _HeroTrendCard extends StatelessWidget {
  const _HeroTrendCard({required this.topic});

  final TendanceTopic topic;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        FunetSpacing.l,
        FunetSpacing.m,
        FunetSpacing.l,
        0,
      ),
      child: FunetPressable(
        onTap: () => TendanceNav.openDetail(context, topic),
        scale: 0.99,
        borderRadius: FunetRadius.postBorder,
        child: ClipRRect(
          borderRadius: FunetRadius.postBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (topic.mediaUrl != null)
                      Image.network(topic.mediaUrl!, fit: BoxFit.cover)
                    else
                      ColoredBox(color: FunetColorRoles.neutralSurface),
                    Positioned(
                      left: 12,
                      top: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '#${topic.rank}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    if (topic.sparkline.isNotEmpty)
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.45),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: TendanceSparkline(
                            values: topic.sparkline,
                            color: FunetColorRoles.onSurface.withOpacity(0.9),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                color: FunetColorRoles.neutralSurface,
                padding: const EdgeInsets.all(FunetSpacing.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${topic.publicationsLabel}'
                      '${topic.subtitle != null ? ' · ${topic.subtitle}' : ''}',
                      style: TextStyle(
                        fontSize: 13,
                        color: FunetColorRoles.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        FunetButton(
                          label: 'Voir la tendance',
                          onPressed: () =>
                              TendanceNav.openDetail(context, topic),
                          variant: FunetButtonVariant.outline,
                          compact: true,
                        ),
                        FunetButton(
                          label: 'Immersif',
                          onPressed: () =>
                              TendanceNav.openImmersive(context, topic),
                          variant: FunetButtonVariant.outline,
                          compact: true,
                        ),
                        Text(
                          TendanceMockData.categoryLabel(topic.category),
                          style: const TextStyle(
                            fontSize: 12,
                            color: FunetColorRoles.tertiaryText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow({required this.topic, this.onChanged});

  final TendanceTopic topic;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final collapsed = TendanceSessionStore.isCollapsed(topic.id);

    return FunetPressable(
      onTap: () => TendanceNav.openDetail(context, topic),
      scale: 0.99,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: FunetSpacing.l,
          vertical: 10,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 36,
              child: Text(
                '#${topic.rank}',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: FunetColorRoles.secondaryText,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    topic.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (!collapsed) ...[
                    const SizedBox(height: 2),
                    Text(
                      [
                        topic.publicationsLabel,
                        if (topic.subtitle != null) topic.subtitle!,
                      ].join(' · '),
                      style: TextStyle(
                        fontSize: 12.5,
                        color: FunetColorRoles.secondaryText,
                      ),
                    ),
                    if (topic.recommendationReason != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        topic.recommendationReason!,
                        style: TextStyle(
                          fontSize: 11,
                          color: FunetColorRoles.tertiaryText,
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            if (!collapsed) _MomentumBadge(momentum: topic.momentum),
            IconButton(
              tooltip: 'Plus',
              onPressed: () => TendanceNav.showMore(
                context,
                topic,
                onChanged: onChanged,
              ),
              icon: FunetIcon(
                FunetSymbols.moreHoriz,
                size: 20,
                color: FunetColorRoles.neutralIcon,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicVisualCard extends StatelessWidget {
  const _TopicVisualCard({required this.topic});

  final TendanceTopic topic;

  @override
  Widget build(BuildContext context) {
    return FunetPressable(
      onTap: () => TendanceNav.openDetail(context, topic),
      scale: 0.98,
      borderRadius: FunetRadius.postBorder,
      child: ClipRRect(
        borderRadius: FunetRadius.postBorder,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (topic.mediaUrl != null)
              Image.network(topic.mediaUrl!, fit: BoxFit.cover)
            else
              ColoredBox(color: FunetColorRoles.neutralSurface),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.8),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#${topic.rank} ${topic.title}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      topic.publicationsLabel,
                      style: TextStyle(
                    fontSize: 11,
                        color: FunetColorRoles.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MomentumBadge extends StatelessWidget {
  const _MomentumBadge({required this.momentum});

  final TendanceMomentum momentum;

  @override
  Widget build(BuildContext context) {
    final label = TendanceMockData.momentumLabel(momentum);
    late final IconData icon;
    double? rotation;

    switch (momentum) {
      case TendanceMomentum.rising:
      case TendanceMomentum.strongRise:
        icon = FunetSymbols.playArrow;
        rotation = -1.5708;
        break;
      case TendanceMomentum.falling:
        icon = FunetSymbols.playArrow;
        rotation = 1.5708;
        break;
      case TendanceMomentum.fresh:
        icon = FunetSymbols.autoAwesome;
        break;
      case TendanceMomentum.stable:
        icon = FunetSymbols.moreHoriz;
        break;
    }

    Widget glyph = FunetIcon(
      icon,
      size: 14,
      color: FunetColorRoles.secondaryText,
    );
    if (rotation != null) {
      glyph = Transform.rotate(angle: rotation, child: glyph);
    }

    return Padding(
      padding: const EdgeInsets.only(top: 2, left: 4),
      child: Column(
        children: [
          glyph,
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: FunetColorRoles.tertiaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _CreatorsRail extends StatelessWidget {
  const _CreatorsRail({
    required this.followed,
    required this.onToggleFollow,
  });

  final Set<String> followed;
  final ValueChanged<String> onToggleFollow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: FunetSpacing.l),
        itemCount: TendanceMockData.creators.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final c = TendanceMockData.creators[i];
          final isFollowing = followed.contains(c.username);
          return Container(
            width: 160,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: FunetColorRoles.neutralSurface,
              borderRadius: FunetRadius.cardBorder,
              border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FunetAvatar(imageUrl: c.avatarUrl, size: FunetAvatarSizes.l),
                const SizedBox(height: 8),
                Text(
                  c.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  '@${c.username}',
                  style: TextStyle(
                    fontSize: 12,
                    color: FunetColorRoles.secondaryText,
                  ),
                ),
                Text(
                  '${c.domain} · ${c.growthLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: FunetColorRoles.tertiaryText,
                  ),
                ),
                const Spacer(),
                FunetFollowControls(
                  following: isFollowing,
                  onFollowChanged: (follow) {
                    // onToggleFollow bascule ; aligner sur l’état demandé.
                    if (follow != isFollowing) onToggleFollow(c.username);
                  },
                  compact: true,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LivesRail extends StatelessWidget {
  const _LivesRail();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: FunetSpacing.l),
        itemCount: TendanceMockData.lives.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final live = TendanceMockData.lives[i];
          return FunetPressable(
            onTap: () {
              final topicId = live.topicId;
              if (topicId != null) {
                final topic = TendanceMockData.topicById(topicId);
                if (topic != null) {
                  TendanceNav.openImmersive(context, topic);
                  return;
                }
              }
            },
            scale: 0.98,
            borderRadius: FunetRadius.postBorder,
            child: SizedBox(
              width: 220,
              child: ClipRRect(
                borderRadius: FunetRadius.postBorder,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      live.thumbUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const ColoredBox(
                        color: FunetColorRoles.neutralSurfaceStrong,
                      ),
                    ),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: FunetColorRoles.liveState,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          live.isFusionLive ? 'Fusion Live' : 'LIVE',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    if (live.hasSubtitles)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.55),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'ST',
                            style: TextStyle(
                              fontSize: 10,
                              color: FunetColorRoles.reactionIcon,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        color: Colors.black.withOpacity(0.55),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              live.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${live.creator} · ${live.viewersLabel} · ${live.language}',
                              style: TextStyle(
                                fontSize: 11,
                                color: FunetColorRoles.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EventsRail extends StatelessWidget {
  const _EventsRail();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: FunetSpacing.l),
        itemCount: TendanceMockData.events.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final e = TendanceMockData.events[i];
          return FunetPressable(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${e.title} — bientôt'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            scale: 0.98,
            borderRadius: FunetRadius.postBorder,
            child: Container(
              width: 240,
              decoration: BoxDecoration(
                borderRadius: FunetRadius.postBorder,
                border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
                color: FunetColorRoles.neutralSurface,
              ),
              clipBehavior: Clip.antiAlias,
              child: Row(
                children: [
                  SizedBox(
                    width: 88,
                    height: double.infinity,
                    child: Image.network(
                      e.mediaUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const ColoredBox(
                        color: FunetColorRoles.neutralSurfaceStrong,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${e.whenLabel} · ${e.placeLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: FunetColorRoles.secondaryText,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            e.interestedLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: FunetColorRoles.tertiaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PickerSheet<T> extends StatelessWidget {
  const _PickerSheet({
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
  });

  final String title;
  final List<T> values;
  final T selected;
  final String Function(T) labelOf;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
            const SizedBox(height: 12),
            for (final v in values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(labelOf(v)),
                trailing: v == selected
                    ? const FunetIcon(
                        FunetSymbols.check,
                        color: FunetColorRoles.activeIndicator,
                      )
                    : null,
                onTap: () => Navigator.pop(context, v),
            ),
          ],
        ),
      ),
    );
  }
}
