import 'package:flutter/material.dart';
import 'package:funet/core/data/abonner_mock_data.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';

class AbonnerFullscreen {
  const AbonnerFullscreen._();

  static void open(BuildContext context) {
    openFunetFullscreen(context, const _AbonnerFullscreenPage());
  }
}

class _AbonnerFullscreenPage extends StatefulWidget {
  const _AbonnerFullscreenPage();

  @override
  State<_AbonnerFullscreenPage> createState() => _AbonnerFullscreenPageState();
}

class _AbonnerFullscreenPageState extends State<_AbonnerFullscreenPage> {
  final _searchController = TextEditingController();
  final Set<String> _following = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SuggestedUser> _filter(List<SuggestedUser> users) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return users;
    return users
        .where((u) => u.username.toLowerCase().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return FunetFullscreenScaffold(
      title: "S'abonner",
      subtitle: 'Découvrir · suivre · créateurs tendance',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Rechercher un utilisateur…',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.45)),
                prefixIcon: Icon(
                  Icons.search,
                  color: FunetColors.cyan.withOpacity(0.9),
                ),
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
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                _UserSection(
                  title: 'Suggestions pour vous',
                  users: _filter(AbonnerMockData.suggested),
                  following: _following,
                  onToggle: _toggleFollow,
                ),
                _UserSection(
                  title: 'Découvrir des personnes',
                  users: _filter(AbonnerMockData.discover),
                  following: _following,
                  onToggle: _toggleFollow,
                ),
                _UserSection(
                  title: 'Amis en commun',
                  users: _filter(AbonnerMockData.mutual),
                  following: _following,
                  onToggle: _toggleFollow,
                ),
                _UserSection(
                  title: 'Créateurs tendance',
                  users: _filter(AbonnerMockData.trending),
                  following: _following,
                  onToggle: _toggleFollow,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _toggleFollow(String username) {
    setState(() {
      if (_following.contains(username)) {
        _following.remove(username);
      } else {
        _following.add(username);
      }
    });
  }
}

class _UserSection extends StatelessWidget {
  const _UserSection({
    required this.title,
    required this.users,
    required this.following,
    required this.onToggle,
  });

  final String title;
  final List<SuggestedUser> users;
  final Set<String> following;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10, top: 8),
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: FunetColors.cyan.withOpacity(0.95),
            ),
          ),
        ),
        for (final user in users)
          _UserRow(
            user: user,
            isFollowing: following.contains(user.username),
            onToggle: () => onToggle(user.username),
          ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _UserRow extends StatelessWidget {
  const _UserRow({
    required this.user,
    required this.isFollowing,
    required this.onToggle,
  });

  final SuggestedUser user;
  final bool isFollowing;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => ProfileNavigation.openSuggested(context, user),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundImage: NetworkImage(user.avatarUrl),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '@${user.username}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${user.country} · ${user.mutualFriends} amis en commun',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.55),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          FilledButton(
            onPressed: onToggle,
            style: FilledButton.styleFrom(
              backgroundColor: isFollowing
                  ? Colors.white.withOpacity(0.12)
                  : FunetColors.cyan.withOpacity(0.22),
              foregroundColor: isFollowing ? Colors.white70 : FunetColors.cyan,
            ),
            child: Text(isFollowing ? 'Abonné' : "S'abonner"),
          ),
        ],
      ),
    );
  }
}
