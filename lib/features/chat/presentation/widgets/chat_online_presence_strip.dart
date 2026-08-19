import 'package:flutter/material.dart';
import 'package:funet/core/data/chat_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_online_contact_card.dart';
import 'package:funet/features/chat/presentation/conversation_page.dart';
import 'package:funet/features/chat/presentation/jarvis_chat_page.dart';
import 'package:funet/features/store/presentation/funet_payments_hub_page.dart';

/// Rangée horizontale Chat — IA en premier, puis contacts (nouvelle carte).
class ChatOnlinePresenceStrip extends StatefulWidget {
  const ChatOnlinePresenceStrip({super.key});

  @override
  State<ChatOnlinePresenceStrip> createState() =>
      _ChatOnlinePresenceStripState();
}

class _ChatOnlinePresenceStripState extends State<ChatOnlinePresenceStrip> {
  MessagingPrivacyMode get _mode => LocalMessagingSettingsRepository.instance
      .get(MockData.currentUser.id)
      .mode;

  Future<void> _changeMode() async {
    await pushFunetPage(context, const FunetMessagingModePage());
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 400;
    final wide = width >= 900;

    final cardW = compact ? 86.0 : (wide ? 100.0 : 92.0);
    // Avatar + paddings + nom + pays.
    final stripH = compact ? 156.0 : 168.0;

    final secureMode = _mode == MessagingPrivacyMode.secure;
    final contacts = secureMode
        ? ChatMockData.secureOnlineContacts()
        : ChatMockData.publicContacts();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding:
              EdgeInsets.fromLTRB(compact ? 10 : 14, 4, compact ? 6 : 10, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  secureMode ? 'Messagerie sécurisée' : 'Messagerie publique',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                    color: FunetColorRoles.tertiaryText,
                  ),
                ),
              ),
              TextButton(
                onPressed: _changeMode,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: FunetColorRoles.secondaryText,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FunetIcon(
                      secureMode ? FunetSymbols.lock : FunetSymbols.publicGlobe,
                      size: 14,
                      color: FunetColorRoles.neutralIcon,
                    ),
                    const SizedBox(width: 4),
                    const Text('Mode', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: stripH,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.fromLTRB(
              compact ? 12 : 16,
              6,
              compact ? 28 : 16,
              4,
            ),
            physics: const BouncingScrollPhysics(),
            itemCount: 1 + contacts.length,
            separatorBuilder: (_, __) => SizedBox(width: compact ? 10 : 12),
            itemBuilder: (context, index) {
              final delay = Duration(milliseconds: 40 * index);
              final child = index == 0
                  ? FunetOnlineContactCard(
                      key: const ValueKey('online-ai'),
                      name: 'Jarvis',
                      country: 'IA',
                      isAi: true,
                      isOnline: true,
                      width: cardW,
                      semanticHint: 'Ouvrir le chat IA',
                      onTap: () => JarvisChatPage.open(context),
                    )
                  : _UserCard(
                      user: contacts[index - 1],
                      width: cardW,
                    );

              return _Appear(delay: delay, child: child);
            },
          ),
        ),
      ],
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user, required this.width});

  final UserProfile user;
  final double width;

  @override
  Widget build(BuildContext context) {
    return FunetOnlineContactCard(
      key: ValueKey('online-${user.id}'),
      name: user.displayName,
      profileUrl: user.profilePicture,
      country: user.country,
      isOnline: user.online,
      width: width,
      semanticHint: 'Ouvrir la conversation',
      onTap: () => ConversationPage.open(context, user),
    );
  }
}

class _Appear extends StatefulWidget {
  const _Appear({required this.child, required this.delay});

  final Widget child;
  final Duration delay;

  @override
  State<_Appear> createState() => _AppearState();
}

class _AppearState extends State<_Appear> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: FunetMotion.appear,
    );
    _opacity = CurvedAnimation(parent: _c, curve: FunetMotion.enterCurve);
    _slide = Tween<Offset>(
      begin: const Offset(0.04, 0.03),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _c, curve: FunetMotion.enterCurve));

    Future<void>.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (FunetMotion.reduce(context)) return widget.child;
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
