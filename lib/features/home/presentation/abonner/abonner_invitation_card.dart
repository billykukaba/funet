import 'package:flutter/material.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_flow_bubble.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/features/home/presentation/abonner/abonner_premium_surfaces.dart';
import 'package:funet/features/home/presentation/theme/home_funet_signature.dart';

/// Carte invitation premium — S’abonner → Invitations.
///
/// Callbacks métier inchangés (accept / decline / block / profil / chat).
class AbonnerInvitationCard extends StatefulWidget {
  const AbonnerInvitationCard({
    super.key,
    required this.invitation,
    required this.typeLabel,
    this.onAccept,
    this.onDecline,
    this.onBlock,
    this.onOpenChat,
  });

  final MessageInvitation invitation;
  final String typeLabel;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onBlock;
  final VoidCallback? onOpenChat;

  @override
  State<AbonnerInvitationCard> createState() => _AbonnerInvitationCardState();
}

class _AbonnerInvitationCardState extends State<AbonnerInvitationCard> {
  var _hovered = false;

  MessageInvitation get inv => widget.invitation;

  void _openProfile() {
    ProfileNavigation.openUser(
      context,
      UserProfile(
        id: inv.senderId,
        username: inv.senderName,
        bio: '',
        profilePicture: inv.senderAvatar,
        coverImage: inv.senderAvatar,
        followersCount: 0,
        likesCount: 0,
        country: '',
        city: '',
        online: false,
        messagingPrivacy: MessagingPrivacy.public,
        achievements: const [],
        subscriptionType: SubscriptionType.free,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final motion = HomeFunetSignature.interactionDuration(context);
    final curve = HomeFunetSignature.interactionCurve(context);
    final reduce = FunetMotion.reduce(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: reduce ? Duration.zero : motion,
        curve: curve,
        padding: const EdgeInsets.all(AbonnerPremiumSurfaces.inviteCardPad),
        decoration: AbonnerPremiumSurfaces.inviteCardDecoration(
          elevated: _hovered,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FunetPressable(
                  onTap: _openProfile,
                  borderRadius: BorderRadius.circular(999),
                  child: Semantics(
                    button: true,
                    label: 'Profil ${inv.senderName}',
                    child: DecoratedBox(
                      decoration:
                          AbonnerPremiumSurfaces.profileAvatarDecoration(),
                      child: FunetAvatar(
                        imageUrl: inv.senderAvatar,
                        size: AbonnerPremiumSurfaces.inviteAvatarSize,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AbonnerPremiumSurfaces.inviteGap),
                Expanded(
                  child: FunetPressable(
                    onTap: _openProfile,
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          inv.senderName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15.5,
                            letterSpacing: 0.12,
                            height: 1.15,
                            color: AbonnerPremiumSurfaces.titleColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.typeLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.35,
                            color: AbonnerPremiumSurfaces.inviteTypeLabel,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _timeAgo(inv.createdAt),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: AbonnerPremiumSurfaces.metaMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (inv.firstMessageIsVoice)
              DecoratedBox(
                decoration: AbonnerPremiumSurfaces.inviteVoiceShellDecoration(),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: funetInvitationVoicePreview(
                    author: inv.senderName,
                    avatar: inv.senderAvatar,
                    transcript: inv.preview,
                    duration: inv.voiceDuration,
                  ),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 10,
                ),
                decoration: AbonnerPremiumSurfaces.inviteMessageDecoration(),
                child: Text(
                  inv.preview,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    letterSpacing: 0.08,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withOpacity(0.86),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (widget.onAccept != null)
                  _InviteActionButton(
                    label: 'Accepter',
                    primary: true,
                    onPressed: widget.onAccept!,
                  ),
                if (widget.onDecline != null)
                  _InviteActionButton(
                    label: 'Refuser',
                    onPressed: widget.onDecline!,
                  ),
                if (widget.onBlock != null)
                  _InviteActionButton(
                    label: 'Bloquer',
                    subtle: true,
                    onPressed: widget.onBlock!,
                  ),
                _InviteTextAction(
                  label: 'Voir le profil',
                  onPressed: _openProfile,
                ),
                if (widget.onOpenChat != null)
                  _InviteTextAction(
                    label: 'Ouvrir Chat',
                    onPressed: widget.onOpenChat!,
                  ),
                Semantics(
                  button: true,
                  label: 'Signaler',
                  child: IconButton(
                    tooltip: 'Signaler',
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Signalement enregistré localement (modération mock)',
                          ),
                        ),
                      );
                    },
                    icon: FunetIcon(
                      FunetSymbols.shield,
                      size: 17,
                      color: FunetColorRoles.neutralIcon.withOpacity(0.72),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _timeAgo(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 60) return 'il y a ${d.inMinutes} min';
    if (d.inHours < 24) return 'il y a ${d.inHours} h';
    return 'il y a ${d.inDays} j';
  }
}

class _InviteActionButton extends StatelessWidget {
  const _InviteActionButton({
    required this.label,
    required this.onPressed,
    this.primary = false,
    this.subtle = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool primary;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    final bg = primary
        ? AbonnerPremiumSurfaces.inviteAcceptFill
        : Colors.transparent;
    final border = primary
        ? AbonnerPremiumSurfaces.inviteAcceptBorder
        : (subtle
            ? AbonnerPremiumSurfaces.hairline.withOpacity(0.7)
            : AbonnerPremiumSurfaces.hairline);
    final fg = primary
        ? Colors.white.withOpacity(0.96)
        : (subtle
            ? Colors.white.withOpacity(0.55)
            : Colors.white.withOpacity(0.82));

    return FunetPressable(
      onTap: onPressed,
      scale: FunetMotion.pressScale,
      borderRadius: BorderRadius.circular(
        AbonnerPremiumSurfaces.magneticRadius,
      ),
      child: Semantics(
        button: true,
        label: label,
        child: Container(
          height: AbonnerPremiumSurfaces.inviteActionHeight,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(
              AbonnerPremiumSurfaces.magneticRadius,
            ),
            border: Border.all(color: border, width: 0.7),
            boxShadow: primary
                ? AbonnerPremiumSurfaces.chromeDepth(strength: 0.5)
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

class _InviteTextAction extends StatelessWidget {
  const _InviteTextAction({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FunetPressable(
      onTap: onPressed,
      child: Semantics(
        button: true,
        label: label,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text(
            '$label →',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.15,
              color: Colors.white.withOpacity(0.58),
            ),
          ),
        ),
      ),
    );
  }
}
