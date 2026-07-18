import 'package:flutter/material.dart';
import 'package:funet/core/data/interaction_mock_data.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';
import 'package:funet/core/theme/funet_icons.dart';

void showFunetLikesSheet(
  BuildContext context, {
  required FunetContentTarget target,
}) {
  showFunetSheet(
    context,
    child: _FunetLikesSheet(target: target),
  );
}

class _FunetLikesSheet extends StatelessWidget {
  const _FunetLikesSheet({required this.target});

  final FunetContentTarget target;

  @override
  Widget build(BuildContext context) {
    final likers = InteractionMockData.likersFor(target.id);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FunetSheetHeader(
          title: 'J\'aime',
          subtitle: '${likers.length} personnes · ${target.title}',
        ),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            itemCount: likers.length,
            itemBuilder: (_, i) {
              final user = likers[i];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(user.avatarUrl),
                ),
                title: Text(
                  user.username,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: FunetIcon(
                  FunetSymbols.favorite,
                  filled: true,
                  color: const Color(0xFFFF3B5C).withOpacity(0.9),
                  size: 20,
                ),
                onTap: () {
                  Navigator.pop(context);
                  ProfileNavigation.openUsername(context, user.username);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
