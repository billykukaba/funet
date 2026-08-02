import 'package:flutter/material.dart';
import 'package:funet/core/data/abonner_mock_data.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_empty_state.dart';
import 'package:funet/core/widgets/funet_follow_controls.dart';
import 'package:funet/core/widgets/funet_search_bar.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';

class AbonnerSheet {
  const AbonnerSheet._();

  static void open(BuildContext context) {
    showFunetSheet(
      context,
      child: const _AbonnerPanel(),
    );
  }
}

class _AbonnerPanel extends StatefulWidget {
  const _AbonnerPanel();

  @override
  State<_AbonnerPanel> createState() => _AbonnerPanelState();
}

class _AbonnerPanelState extends State<_AbonnerPanel> {
  final _searchController = TextEditingController();
  final Set<String> _following = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final users = query.isEmpty
        ? AbonnerMockData.suggested
        : AbonnerMockData.suggested
            .where((u) => u.username.toLowerCase().contains(query))
            .toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const FunetSheetHeader(
          title: "S'abonner",
          subtitle: 'Ajouter des amis · découvrir des créateurs',
        ),
        Padding(
          padding: FunetSpacing.pagePaddingH,
          child: FunetSearchBar(
            controller: _searchController,
            hintText: 'Rechercher un utilisateur…',
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: FunetSpacing.m),
        Padding(
          padding: FunetSpacing.pagePaddingH,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Suggestions pour vous',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white.withOpacity(0.85),
              ),
            ),
          ),
        ),
        const SizedBox(height: FunetSpacing.s),
        Flexible(
          child: users.isEmpty
              ? const FunetEmptyState.search(compact: true)
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: users.length,
                  itemBuilder: (_, i) {
                    final user = users[i];
                    final isFollowing = _following.contains(user.username);

                    return ListTile(
                      contentPadding: FunetSpacing.pagePaddingH,
                      leading: FunetAvatar(
                        imageUrl: user.avatarUrl,
                        size: FunetAvatarSizes.l,
                      ),
                      title: Text('@${user.username}'),
                      subtitle: Text(
                        '${user.country} · ${user.mutualFriends} amis en commun',
                        style: TextStyle(color: Colors.white.withOpacity(0.55)),
                      ),
                      trailing: FunetFollowControls(
                        following: isFollowing,
                        compact: true,
                        onFollowChanged: (follow) {
                          setState(() {
                            if (follow) {
                              _following.add(user.username);
                            } else {
                              _following.remove(user.username);
                            }
                          });
                        },
                      ),
                    );
                  },
                ),
        ),
        const SizedBox(height: FunetSpacing.m),
      ],
    );
  }
}
