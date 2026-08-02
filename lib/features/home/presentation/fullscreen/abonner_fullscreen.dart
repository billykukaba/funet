import 'package:flutter/material.dart';
import 'package:funet/core/data/abonner_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/integrity/integrity_repository.dart';
import 'package:funet/core/messaging/messaging_models.dart';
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
import 'package:funet/features/home/presentation/invitations/funet_invitations_page.dart';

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
  final _invites = LocalMessageInvitationRepository.instance;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _invites.addListener(_onInvites);
  }

  @override
  void dispose() {
    _invites.removeListener(_onInvites);
    _tabs.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onInvites() {
    if (mounted) setState(() {});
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
    final pending = _invites.pendingCount('me');

    return FunetFullscreenScaffold(
      title: "S'abonner",
      subtitle: 'Découvrir · Invitations · relations',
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
                    const Text('Invitations'),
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
                const FunetInvitationsPage(embedded: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _discoverTab() {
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
  });

  final SuggestedUser user;
  final bool isFollowing;
  final ValueChanged<bool> onFollowChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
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
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    user.mutualFriends > 0
                        ? '${user.country} · ${user.mutualFriends} amis en commun'
                        : user.country,
                    style: TextStyle(
                      color: FunetColorRoles.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          FunetFollowControls(
            following: isFollowing,
            onFollowChanged: onFollowChanged,
          ),
        ],
      ),
    );
  }
}
