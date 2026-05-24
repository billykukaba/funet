import 'package:flutter/material.dart';
import 'package:funet/core/data/abonner_mock_data.dart';
import 'package:funet/core/theme/funet_colors.dart';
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
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Rechercher un utilisateur…',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.45)),
              prefixIcon: Icon(Icons.search, color: FunetColors.cyan.withOpacity(0.9)),
              filled: true,
              fillColor: Colors.white.withOpacity(0.06),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Suggestions pour vous',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: FunetColors.cyan.withOpacity(0.9),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: users.length,
            itemBuilder: (_, i) {
              final user = users[i];
              final isFollowing = _following.contains(user.username);

              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(user.avatarUrl),
                ),
                title: Text('@${user.username}'),
                subtitle: Text(
                  '${user.country} · ${user.mutualFriends} amis en commun',
                  style: TextStyle(color: Colors.white.withOpacity(0.55)),
                ),
                trailing: FilledButton(
                  onPressed: () {
                    setState(() {
                      if (isFollowing) {
                        _following.remove(user.username);
                      } else {
                        _following.add(user.username);
                      }
                    });
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: isFollowing
                        ? Colors.white.withOpacity(0.12)
                        : FunetColors.cyan.withOpacity(0.22),
                    foregroundColor:
                        isFollowing ? Colors.white70 : FunetColors.cyan,
                  ),
                  child: Text(isFollowing ? 'Abonné' : "S'abonner"),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
