import 'package:flutter/material.dart';
import 'package:funet/core/data/abonner_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/integrity/integrity_repository.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/social/relationship_models.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_empty_state.dart';
import 'package:funet/core/widgets/funet_follow_controls.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/core/widgets/funet_search_bar.dart';
import 'package:funet/core/user/funet_current_user_store.dart';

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

class _AbonnerFullscreenPageState extends State<_AbonnerFullscreenPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _searchController = TextEditingController();
  final Set<String> _following = {};
  final _relations = LocalRelationshipRepository.instance;
  var _seeded = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _seedFollowBacks();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _seedFollowBacks() {
    if (_seeded) return;
    _seeded = true;
    final me = FunetCurrentUserStore.instance.user.id;
    for (final user in AbonnerMockData.followBack) {
      final incoming = _relations.get(user.username, me);
      final mine = _relations.get(me, user.username);
      if (!incoming.isFollowing && !mine.isFollowing && !mine.isBlocked) {
        incoming.isFollowing = true;
        mine.isFollowedBy = true;
      }
    }
  }

  List<SuggestedUser> get _followBacks {
    final me = FunetCurrentUserStore.instance.user.id;
    final waiting = AbonnerMockData.followBack.where((user) {
      final mine = _relations.get(me, user.username);
      return mine.isFollowedBy && !mine.isFollowing && !mine.isBlocked;
    }).toList()
      ..sort((a, b) => b.mutualFriends.compareTo(a.mutualFriends));
    return _filter(waiting);
  }

  List<SuggestedUser> _filter(List<SuggestedUser> users) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return users;
    return users
        .where((u) => u.username.toLowerCase().contains(query))
        .toList();
  }

  Future<void> _toggleFollow(String username) async {
    final me = MockData.currentUser.id;
    final integrity = await LocalIntegrityRepository.instance.intendFollow(
      userId: me,
      targetUserId: username,
    );
    if (!integrity.accepted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(integrity.reason ?? 'Action refusée')),
      );
      return;
    }

    final currently = _following.contains(username);
    if (currently) {
      await LocalRelationshipRepository.instance.unfollow(me, username);
      setState(() => _following.remove(username));
    } else {
      final rel =
          await LocalRelationshipRepository.instance.follow(me, username);
      setState(() => _following.add(username));
      if (rel.isFriend && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Abonnement réciproque — vous êtes maintenant amis. '
              'La messagerie suit toujours les règles de confidentialité.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pending = _followBacks.length;

    return FunetFullscreenScaffold(
      title: 'Suivre',
      subtitle: 'Personnes à découvrir · suivis en retour',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TabBar(
            controller: _tabs,
            tabs: [
              const Tab(text: 'Découvrir'),
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Suivis en retour'),
                    if (pending > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: FunetColorRoles.activeNavFill,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: FunetColorRoles.activeNavBorder,
                          ),
                        ),
                        child: Text(
                          '$pending',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _discoverTab(),
                _followBackTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _discoverTab() {
    final suggested = _filter(AbonnerMockData.suggested)
      ..sort((a, b) => b.mutualFriends.compareTo(a.mutualFriends));
    final discover = _filter(AbonnerMockData.discover)
      ..sort((a, b) => b.mutualFriends.compareTo(a.mutualFriends));
    final mutual = _filter(AbonnerMockData.mutual)
      ..sort((a, b) => b.mutualFriends.compareTo(a.mutualFriends));
    final trending = _filter(AbonnerMockData.trending)
      ..sort((a, b) => b.mutualFriends.compareTo(a.mutualFriends));
    final hasResults = [
      suggested,
      discover,
      mutual,
      trending,
    ].any((users) => users.isNotEmpty);

    return Column(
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
    );
  }

  Widget _followBackTab() {
    final users = _followBacks;
    return Column(
      children: [
        Padding(
          padding: FunetSpacing.pagePaddingH,
          child: FunetSearchBar(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            hintText: 'Rechercher un suivi en retour…',
          ),
        ),
        const SizedBox(height: FunetSpacing.m),
        Expanded(
          child: users.isEmpty
              ? const FunetEmptyState(
                  title: 'Aucun suivi en retour',
                  message:
                      'Les comptes qui vous suivent déjà apparaîtront ici. Les suivre en retour vous rend amis.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  children: [
                    Text(
                      'Classés par amis en commun',
                      style: TextStyle(
                        color: FunetColorRoles.secondaryText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (var i = 0; i < users.length; i++)
                      _UserRow(
                        user: users[i],
                        rank: i + 1,
                        isFollowing: false,
                        followLabel: 'Suivre en retour',
                        onFollowChanged: (follow) {
                          if (follow) _toggleFollow(users[i].username);
                        },
                      ),
                  ],
                ),
        ),
      ],
    );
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
            onFollowChanged: (follow) {
              final currently = following.contains(user.username);
              if (follow != currently) onToggle(user.username);
            },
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
    required this.onFollowChanged,
    this.rank,
    this.followLabel,
  });

  final SuggestedUser user;
  final bool isFollowing;
  final ValueChanged<bool> onFollowChanged;
  final int? rank;
  final String? followLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: FunetColorRoles.neutralSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          child: Row(
            children: [
              if (rank != null) ...[
                SizedBox(
                  width: 22,
                  child: Text(
                    '$rank',
                    style: TextStyle(
                      color: FunetColorRoles.activeNavBorder,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
              GestureDetector(
                onTap: () => ProfileNavigation.openSuggested(context, user),
                child: FunetAvatar(imageUrl: user.avatarUrl, size: 48),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => ProfileNavigation.openSuggested(context, user),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.username,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        user.mutualFriends > 0
                            ? '${user.country} · ${user.mutualFriends} en commun'
                            : user.country,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: FunetColorRoles.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              followLabel == null
                  ? FunetFollowControls(
                      following: isFollowing,
                      compact: true,
                      onFollowChanged: onFollowChanged,
                    )
                  : FilledButton(
                      onPressed: isFollowing
                          ? null
                          : () => onFollowChanged(true),
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: Text(isFollowing ? 'Amis' : followLabel!),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
