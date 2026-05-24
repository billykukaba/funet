import 'package:flutter/material.dart';
import 'package:funet/core/data/home_mock_data.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';

class AlertesFullscreen {
  const AlertesFullscreen._();

  static void open(BuildContext context) {
    openFunetFullscreen(context, const _AlertesFullscreenPage());
  }
}

class _AlertesFullscreenPage extends StatefulWidget {
  const _AlertesFullscreenPage();

  @override
  State<_AlertesFullscreenPage> createState() => _AlertesFullscreenPageState();
}

class _AlertesFullscreenPageState extends State<_AlertesFullscreenPage> {
  AlertCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final grouped = <AlertCategory, List<FunetNotification>>{};
    for (final n in HomeMockData.notifications) {
      if (_filter != null && n.category != _filter) continue;
      grouped.putIfAbsent(n.category, () => []).add(n);
    }

    return FunetFullscreenScaffold(
      title: 'Alertes',
      subtitle: 'Centre de notifications FUNET',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _FilterChip(
                  label: 'Tout',
                  selected: _filter == null,
                  onTap: () => setState(() => _filter = null),
                ),
                for (final category in AlertCategory.values)
                  _FilterChip(
                    label: HomeMockData.alertCategoryLabel(category),
                    selected: _filter == category,
                    onTap: () => setState(() => _filter = category),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                for (final category in grouped.keys) ...[
                  _SectionHeader(
                    title: HomeMockData.alertCategoryLabel(category),
                  ),
                  for (final notification in grouped[category]!)
                    _NotificationTile(notification: notification),
                  const SizedBox(height: 16),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        backgroundColor: Colors.white.withOpacity(0.06),
        selectedColor: FunetColors.cyan.withOpacity(0.2),
        labelStyle: TextStyle(
          color: selected ? FunetColors.cyan : Colors.white70,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide.none,
        showCheckmark: false,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: FunetColors.cyan.withOpacity(0.95),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification});

  final FunetNotification notification;

  @override
  Widget build(BuildContext context) {
    final actor = notification.actorUsername;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: actor != null
            ? () => ProfileNavigation.openUsername(context, actor)
            : null,
        borderRadius: BorderRadius.circular(16),
        child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.notifications_active_outlined,
              color: FunetColors.cyan.withOpacity(0.9), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  notification.body,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white.withOpacity(0.7)),
                ),
              ],
            ),
          ),
          Flexible(
            child: Text(
              notification.timeAgo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withOpacity(0.45),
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
