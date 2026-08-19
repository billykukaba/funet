import 'package:flutter/material.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/data/profile_mock_data.dart';
import 'package:funet/core/messaging/messaging_access.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/settings/data/moi_settings_data.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_follow_button.dart';
import 'package:funet/core/widgets/funet_follow_controls.dart';
import 'package:funet/features/chat/presentation/conversation_page.dart';
import 'package:funet/features/profile/presentation/widgets/funet_profile_cover_header.dart';
import 'package:funet/features/profile/presentation/widgets/profile_content_grid.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/widgets/funet_section_chrome.dart';
import 'package:funet/core/user/funet_current_user_store.dart';

enum _ProfileSection { publications, visibilites }

/// Unified creator profile — rankings, explore, feed, abonnements, etc.
class UserProfilePage extends StatefulWidget {
  const UserProfilePage({
    super.key,
    required this.user,
    this.showBackButton = true,
    this.embedded = false,
    this.avatarHeroTag,
  });

  final UserProfile user;
  final bool showBackButton;
  final bool embedded;

  /// Tag Hero continu depuis le feed / liste (évite collisions multi-avatars).
  final Object? avatarHeroTag;

  static void open(
    BuildContext context,
    UserProfile user, {
    Object? avatarHeroTag,
  }) {
    openFunetFullscreen(
      context,
      UserProfilePage(user: user, avatarHeroTag: avatarHeroTag),
    );
  }

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  _ProfileSection _section = _ProfileSection.publications;
  bool _following = false;

  bool get _isSelf =>
      FunetCurrentUserStore.instance.isCurrentUserId(widget.user.id);

  bool get _canMessage => canShowMessageButtonForProfiles(
        viewer: MockData.currentUser,
        profileOwner: widget.user,
      );

  UserProfile get user =>
      _isSelf ? FunetCurrentUserStore.instance.user : widget.user;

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
    if (_isSelf) {
      return ListenableBuilder(
        listenable: FunetCurrentUserStore.instance,
        builder: (context, _) => _buildProfile(context),
      );
    }
    return _buildProfile(context);
  }

  Widget _buildProfile(BuildContext context) {
    final publications = ProfileMockData.publicationsFor(user);
    final visibilites = ProfileMockData.visibilitesFor(user);
    final items =
        _section == _ProfileSection.publications ? publications : visibilites;

    final scrollView = CustomScrollView(
      slivers: [
        if (widget.showBackButton)
          SliverToBoxAdapter(
            child: Row(
              children: [
                FunetBackIconButton(color: FunetColorRoles.neutralIcon),
                const Spacer(),
                IconButton(
                  onPressed: () => FunetInteractions.openSearch(
                    context,
                    scope: FunetSearchScope.profile,
                    hint: 'Rechercher un créateur…',
                  ),
                  icon: const FunetIcon(FunetSymbols.search),
                  color: FunetColorRoles.neutralIcon,
                ),
              ],
            ),
          ),
        SliverToBoxAdapter(
          child: _ProfileHeader(
            user: user,
            publicationsCount: publications.length,
            avatarHeroTag: widget.avatarHeroTag,
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: _ActionRow(
              isSelf: _isSelf,
              following: _following,
              canMessage: _canMessage,
              onSubscribe: (v) => setState(() => _following = v),
              onMessage: _openMessage,
            ),
          ),
        ),
        const SliverToBoxAdapter(
          child: FunetHairline(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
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
            duration: FunetMotion.duration(context, FunetMotion.medium),
            switchInCurve: FunetMotion.curve(context),
            switchOutCurve: FunetMotion.curve(context, FunetMotion.exitCurve),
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

  Future<void> _openMessage() async {
    final result = await openMessageFlow(
      viewer: MockData.currentUser,
      profileOwner: user,
    );
    if (!mounted) return;
    switch (result) {
      case MessageOpenResult.openedConversation:
        for (final chatUser in MockData.chatUsers) {
          if (chatUser.username == user.username) {
            ConversationPage.open(context, chatUser);
            return;
          }
        }
        ConversationPage.open(context, user);
      case MessageOpenResult.invitationCreated:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Invitation envoyée. Elle apparaît dans Home → S’abonner → '
              'Invitations — pas dans Chat.',
            ),
          ),
        );
      case MessageOpenResult.invitationRejected:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invitation refusée (limite ou règle d’intégrité).'),
          ),
        );
      case MessageOpenResult.denied:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Messagerie sécurisée : seuls les contacts autorisés peuvent écrire.',
            ),
          ),
        );
    }
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.user,
    required this.publicationsCount,
    this.avatarHeroTag,
  });

  final UserProfile user;
  final int publicationsCount;
  final Object? avatarHeroTag;

  @override
  Widget build(BuildContext context) {
    return FunetProfileCoverHeader(
      user: user,
      avatarHeroTag: avatarHeroTag,
      bottom: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final ringSize = constraints.maxWidth < 340 ? 68.0 : 82.0;
              final ringGap = constraints.maxWidth < 360 ? 8.0 : 12.0;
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
                  SizedBox(width: ringGap),
                  _StatRing(
                    value: _formatCount(publicationsCount),
                    label: 'Pubs',
                    size: ringSize,
                  ),
                ],
              );
            },
          ),
          if (user.country.isNotEmpty || user.city.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              [
                if (user.city.isNotEmpty) user.city,
                if (user.country.isNotEmpty) user.country,
              ].join(' · '),
              style: FunetTypography.labelSmall(
                color: FunetColorRoles.tertiaryText,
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
        color: FunetSurfaces.translucent,
        border: Border.all(color: FunetSurfaces.hairlineStrong),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: FunetTypography.titleSmall(),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: FunetTypography.labelSmall(
              color: FunetColorRoles.tertiaryText,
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
  final ValueChanged<bool> onSubscribe;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    if (isSelf) {
      return Row(
        children: [
          Expanded(
            child: FunetButton(
              label: 'Modifier le profil',
              icon: const FunetIcon(FunetSymbols.edit, size: 18),
              variant: FunetButtonVariant.secondary,
              expanded: true,
              compact: true,
              onPressed: () => openMoiSettings(context),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FunetButton(
              label: 'Partager',
              icon: const FunetIcon(FunetSymbols.share, size: 18),
              variant: FunetButtonVariant.outline,
              expanded: true,
              compact: true,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Lien de profil prêt à partager (démo).'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ),
        ],
      );
    }

    return FunetFollowControls(
      following: following,
      onFollowChanged: onSubscribe,
      expanded: true,
      messageButton: canMessage
          ? FunetMessageButton(
              onPressed: onMessage,
              expanded: true,
              icon: const FunetIcon(
                FunetSymbols.message,
                size: 18,
                color: Colors.white,
                weight: 500,
              ),
            )
          : null,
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
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: FunetSurfaces.panelDecoration(
          radius: BorderRadius.circular(14),
          elevated: false,
        ),
        child: Row(
          children: [
            Expanded(
              child: _SectionChip(
                label: 'Publications',
                selected: section == _ProfileSection.publications,
                onTap: () => onChanged(_ProfileSection.publications),
              ),
            ),
            Expanded(
              child: _SectionChip(
                label: 'Visibilités',
                selected: section == _ProfileSection.visibilites,
                onTap: () => onChanged(_ProfileSection.visibilites),
              ),
            ),
          ],
        ),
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
      color: selected ? FunetColorRoles.brandAccentSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Center(
            child: Text(
              label,
              style: FunetTypography.labelLarge(
                color: selected
                    ? FunetColorRoles.activeIndicator
                    : FunetColorRoles.inactiveIndicator,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
