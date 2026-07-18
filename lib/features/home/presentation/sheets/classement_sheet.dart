import 'package:flutter/material.dart';
import 'package:funet/core/data/home_mock_data.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';

class ClassementSheet {
  const ClassementSheet._();

  static void open(BuildContext context) {
    showFunetSheet(
      context,
      child: const _ClassementPicker(),
    );
  }

  static void openRankingList(BuildContext context, RankingScope scope) {
    showFunetSheet(
      context,
      child: _ClassementList(scope: scope),
    );
  }
}

class _ClassementPicker extends StatelessWidget {
  const _ClassementPicker();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const FunetSheetHeader(
          title: 'Classement',
          subtitle: 'Quel classement voulez-vous voir ?',
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final scope in HomeMockData.rankingScopes)
                FunetSheetTile(
                  icon: FunetSymbols.emojiEvents,
                  label: HomeMockData.rankingScopeLabel(scope),
                  onTap: () {
                    final host = context;
                    Navigator.pop(host);
                    ClassementSheet.openRankingList(host, scope);
                  },
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }
}

class _ClassementList extends StatelessWidget {
  const _ClassementList({required this.scope});

  final RankingScope scope;

  @override
  Widget build(BuildContext context) {
    final entries = HomeMockData.rankingFor(scope);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FunetSheetHeader(
          title: HomeMockData.rankingScopeLabel(scope),
          subtitle: 'Classé par likes totaux',
        ),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: entries.length,
            itemBuilder: (_, i) => _RankingRow(entry: entries[i]),
          ),
        ),
        const SizedBox(height: 12),
      ],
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
        onTap: () {
          Navigator.pop(context);
          ProfileNavigation.openRanking(context, entry);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: FunetColors.cyan.withOpacity(0.12),
                ),
                child: Text(
                  '#${entry.rank}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: FunetColors.cyan.withOpacity(0.95),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      entry.country,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${entry.likes} likes',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: FunetColors.cyan.withOpacity(0.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
