import 'package:flutter/material.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/data/profile_mock_data.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/features/chat/presentation/conversation_page.dart';
import 'package:funet/features/profile/presentation/widgets/profile_content_grid.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';

enum _ProfileSection { publications, visibilites }

/// Unified creator profile — rankings, explore, feed, abonnements, etc.
class UserProfilePage extends StatefulWidget {
  const UserProfilePage({
    super.key,
    required this.user,
    this.showBackButton = true,
    this.embedded = false,
  });

  final UserProfile user;
  final bool showBackButton;
  final bool embedded;

  static void open(BuildContext context, UserProfile user) {
    openFunetFullscreen(context, UserProfilePage(user: user));
  }

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  _ProfileSection _section = _ProfileSection.publications;
  bool _following = false;

  bool get _isSelf => widget.user.id == MockData.currentUser.id;

  bool get _canMessage =>
      !_isSelf && widget.user.messagingPrivacy == MessagingPrivacy.public;

  UserProfile get user => widget.user;

  @override
  void initState() {
    super.initState();
    ContextEngine.instance.updateContext(
      openProfileId: user.id,
      openProfileUsername: user.username,
    );
  }

  @override
  void dispose() {
    ContextEngine.instance.updateContext(clearOpenProfile: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final publications = ProfileMockData.publicationsFor(user);
    final visibilites = ProfileMockData.visibilitesFor(user);
    final items = _section == _ProfileSection.publications
        ? publications
        : visibilites;

    final scrollView = CustomScrollView(
          slivers: [
            if (widget.showBackButton)
              SliverToBoxAdapter(
                child: Row(
                  children: [
                    FunetBackIconButton(color: FunetColors.cyan),
                    const Spacer(),
                    IconButton(
                      onPressed: () => FunetInteractions.openSearch(
                        context,
                        scope: FunetSearchScope.profile,
                        hint: 'Rechercher un créateur…',
                      ),
                      icon: const Icon(Icons.search),
                      color: FunetColors.cyan,
                    ),
                  ],
                ),
              ),
            SliverToBoxAdapter(child: _ProfileHeader(user: user)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: _ActionRow(
                  isSelf: _isSelf,
                  following: _following,
                  canMessage: _canMessage,
                  onSubscribe: () => setState(() => _following = !_following),
                  onMessage: _openMessage,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: _SectionPicker(
                  section: _section,
                  onChanged: (s) => setState(() => _section = s),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: KeyedSubtree(
                  key: ValueKey(_section),
                  child: ProfileContentGrid(items: items),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        );

    if (widget.embedded) return scrollView;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FunetBackgroundLayer(
        scope: FunetBackgroundScope.profile,
        child: SafeArea(child: scrollView),
      ),
    );
  }

  void _openMessage() {
    for (final chatUser in MockData.chatUsers) {
      if (chatUser.username == user.username) {
        ConversationPage.open(context, chatUser);
        return;
      }
    }
    ConversationPage.open(context, user);
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final UserProfile user;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: FunetColors.cyan.withOpacity(0.45),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: FunetColors.cyan.withOpacity(0.15),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 52,
              backgroundImage: NetworkImage(user.profilePicture),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            user.username,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          if (user.bio.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              user.bio,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.62),
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final ringSize = constraints.maxWidth < 340 ? 72.0 : 88.0;
              final ringGap = constraints.maxWidth < 340 ? 12.0 : 16.0;
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _StatRing(
                    value: _formatCount(user.followersCount),
                    label: 'Abonnés',
                    size: ringSize,
                  ),
                  SizedBox(width: ringGap),
                  _StatRing(
                    value: _formatCount(user.likesCount),
                    label: 'Likes',
                    size: ringSize,
                  ),
                ],
              );
            },
          ),
          if (user.country.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              user.country,
              style: TextStyle(
                fontSize: 12,
                color: FunetColors.cyan.withOpacity(0.7),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatCount(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return '$value';
  }
}

class _StatRing extends StatelessWidget {
  const _StatRing({
    required this.value,
    required this.label,
    this.size = 88,
  });

  final String value;
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.04),
        border: Border.all(color: FunetColors.cyan.withOpacity(0.35)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: FunetColors.cyan,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withOpacity(0.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.isSelf,
    required this.following,
    required this.canMessage,
    required this.onSubscribe,
    required this.onMessage,
  });

  final bool isSelf;
  final bool following;
  final bool canMessage;
  final VoidCallback onSubscribe;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    if (isSelf) return const SizedBox.shrink();

    return Row(
      children: [
        Expanded(
          child: FilledButton(
            onPressed: onSubscribe,
            style: FilledButton.styleFrom(
              backgroundColor: following
                  ? Colors.white.withOpacity(0.12)
                  : FunetColors.cyan.withOpacity(0.22),
              foregroundColor: following ? Colors.white70 : FunetColors.cyan,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(following ? 'Abonné' : "S'abonner"),
          ),
        ),
        if (canMessage) ...[
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onMessage,
              icon: const Icon(Icons.message_outlined, size: 18),
              label: const Text('Message'),
              style: OutlinedButton.styleFrom(
                foregroundColor: FunetColors.cyan,
                side: BorderSide(color: FunetColors.cyan.withOpacity(0.45)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionPicker extends StatelessWidget {
  const _SectionPicker({
    required this.section,
    required this.onChanged,
  });

  final _ProfileSection section;
  final ValueChanged<_ProfileSection> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        children: [
          Expanded(
            child: _SectionChip(
              label: 'Publications',
              selected: section == _ProfileSection.publications,
              onTap: () => onChanged(_ProfileSection.publications),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _SectionChip(
              label: 'Visibilités',
              selected: section == _ProfileSection.visibilites,
              onTap: () => onChanged(_ProfileSection.visibilites),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionChip extends StatelessWidget {
  const _SectionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? FunetColors.cyan.withOpacity(0.18)
          : Colors.white.withOpacity(0.06),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected
                    ? FunetColors.cyan
                    : Colors.white.withOpacity(0.75),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
