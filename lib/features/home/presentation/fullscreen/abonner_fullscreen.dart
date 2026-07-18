import 'package:flutter/material.dart';
import 'package:funet/core/data/abonner_mock_data.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_empty_state.dart';
import 'package:funet/core/widgets/funet_follow_button.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/core/widgets/funet_search_bar.dart';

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
    final suggested = _filter(AbonnerMockData.suggested);
    final discover = _filter(AbonnerMockData.discover);
    final mutual = _filter(AbonnerMockData.mutual);
    final trending = _filter(AbonnerMockData.trending);
    final hasResults = [
      suggested,
      discover,
      mutual,
      trending,
    ].any((users) => users.isNotEmpty);

    return FunetFullscreenScaffold(
      title: "S'abonner",
      subtitle: 'Découvrir · suivre · créateurs tendance',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: FunetSpacing.pagePaddingH,
            child: FunetSearchBar(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              hintText: 'Rechercher un utilisateur…',
            ),
          ),
          const SizedBox(height: FunetSpacing.m),
          Expanded(
            child: hasResults
                ? ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      _UserSection(
                        title: 'Suggestions pour vous',
                        users: suggested,
                        following: _following,
                        onToggle: _toggleFollow,
                      ),
                      _UserSection(
                        title: 'Découvrir des personnes',
                        users: discover,
                        following: _following,
                        onToggle: _toggleFollow,
                      ),
                      _UserSection(
                        title: 'Amis en commun',
                        users: mutual,
                        following: _following,
                        onToggle: _toggleFollow,
                      ),
                      _UserSection(
                        title: 'Créateurs tendance',
                        users: trending,
                        following: _following,
                        onToggle: _toggleFollow,
                      ),
                    ],
                  )
                : const FunetEmptyState.search(),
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
              color: FunetColorRoles.onSurface.withOpacity(0.92),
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
                      FunetAvatar(
                        imageUrl: user.avatarUrl,
                        size: FunetAvatarSizes.l,
                      ),
                      const SizedBox(width: FunetSpacing.m),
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
          FunetFollowButton(
            following: isFollowing,
            onPressed: onToggle,
            compact: true,
          ),
        ],
      ),
    );
  }
}
