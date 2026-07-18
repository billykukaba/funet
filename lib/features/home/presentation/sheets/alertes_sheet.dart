import 'package:flutter/material.dart';
import 'package:funet/core/data/home_mock_data.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';

class AlertesSheet {
  const AlertesSheet._();

  static void open(BuildContext context) {
    showFunetSheet(
      context,
      child: const _AlertesCenter(),
    );
  }
}

class _AlertesCenter extends StatefulWidget {
  const _AlertesCenter();

  @override
  State<_AlertesCenter> createState() => _AlertesCenterState();
}

class _AlertesCenterState extends State<_AlertesCenter> {
  AlertCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final items = _filter == null
        ? HomeMockData.notifications
        : HomeMockData.notifications
            .where((n) => n.category == _filter)
            .toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const FunetSheetHeader(
          title: 'Alertes',
          subtitle: 'Centre de notifications FUNET',
        ),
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
              for (final c in AlertCategory.values)
                _FilterChip(
                  label: _shortLabel(c),
                  selected: _filter == c,
                  onTap: () => setState(() => _filter = c),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Flexible(
          child: items.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'Aucune alerte dans cette catégorie.',
                    style: TextStyle(color: Colors.white.withOpacity(0.6)),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  itemBuilder: (_, i) => _NotificationTile(item: items[i]),
                ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  String _shortLabel(AlertCategory c) {
    switch (c) {
      case AlertCategory.likes:
        return 'Likes';
      case AlertCategory.comments:
        return 'Comments';
      case AlertCategory.follows:
        return 'Follows';
      case AlertCategory.liveAnnouncements:
        return 'Live';
      case AlertCategory.discovertEvents:
        return 'Discovert';
      case AlertCategory.mentions:
        return 'Mentions';
      case AlertCategory.messages:
        return 'Messages';
    }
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
        checkmarkColor: FunetColors.cyan,
        labelStyle: TextStyle(
          color: selected ? FunetColors.cyan : Colors.white70,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
        side: BorderSide.none,
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item});

  final FunetNotification item;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        _iconFor(item.category),
        color: FunetColors.cyan,
      ),
      title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(item.body),
      trailing: Text(
        item.timeAgo,
        style: TextStyle(
          fontSize: 11,
          color: Colors.white.withOpacity(0.5),
        ),
      ),
    );
  }

  IconData _iconFor(AlertCategory c) {
    switch (c) {
      case AlertCategory.likes:
        return FunetSymbols.favorite;
      case AlertCategory.comments:
        return FunetSymbols.chatBubble;
      case AlertCategory.follows:
        return FunetSymbols.personAdd;
      case AlertCategory.liveAnnouncements:
        return FunetSymbols.sensors;
      case AlertCategory.discovertEvents:
        return FunetSymbols.event;
      case AlertCategory.mentions:
        return FunetSymbols.alternateEmail;
      case AlertCategory.messages:
        return FunetSymbols.send;
    }
  }
}
