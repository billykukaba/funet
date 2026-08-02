import 'package:flutter/material.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/social/relationship_models.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_empty_state.dart';
import 'package:funet/core/widgets/funet_flow_bubble.dart';
import 'package:funet/features/chat/presentation/conversation_page.dart';
import 'package:funet/core/models/user_profile.dart';

enum InvitationFilter {
  all,
  messages,
  follows,
  friendships,
  fusion,
  recent,
  pending,
}

/// Page Invitations — Home → S’abonner → Invitations.
class FunetInvitationsPage extends StatefulWidget {
  const FunetInvitationsPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<FunetInvitationsPage> createState() => _FunetInvitationsPageState();
}

class _FunetInvitationsPageState extends State<FunetInvitationsPage> {
  final _repo = LocalMessageInvitationRepository.instance;
  final _convRepo = LocalConversationRepository.instance;
  var _filter = InvitationFilter.pending;

  @override
  void initState() {
    super.initState();
    _repo.addListener(_refresh);
  }

  @override
  void dispose() {
    _repo.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  List<MessageInvitation> get _items {
    final all = _repo.allFor('me');
    switch (_filter) {
      case InvitationFilter.all:
        return all;
      case InvitationFilter.pending:
        return all
            .where((i) => i.status == MessageInvitationStatus.pending)
            .toList();
      case InvitationFilter.messages:
        return all
            .where((i) => i.type == MessageInvitationType.message)
            .toList();
      case InvitationFilter.follows:
        return all
            .where((i) => i.type == MessageInvitationType.followRequest)
            .toList();
      case InvitationFilter.friendships:
        return all
            .where((i) => i.type == MessageInvitationType.friendship)
            .toList();
      case InvitationFilter.fusion:
        return all
            .where((i) => i.type == MessageInvitationType.fusion)
            .toList();
      case InvitationFilter.recent:
        return all.take(10).toList();
    }
  }

  String _typeLabel(MessageInvitationType t) {
    switch (t) {
      case MessageInvitationType.message:
        return 'Message';
      case MessageInvitationType.followRequest:
        return 'Abonnement';
      case MessageInvitationType.friendship:
        return 'Amitié';
      case MessageInvitationType.fusion:
        return 'Fusion';
    }
  }

  Future<void> _accept(MessageInvitation inv) async {
    await _repo.accept(inv.id);
    if (inv.type == MessageInvitationType.message) {
      await _convRepo.acceptInvitationAsConversation(inv);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Invitation acceptée — conversation disponible dans Chat',
          ),
        ),
      );
    } else if (inv.type == MessageInvitationType.followRequest) {
      await LocalRelationshipRepository.instance.follow(inv.senderId, 'me');
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final pending = _repo.pendingCount('me');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.embedded)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                Text(
                  'Invitations',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                if (pending > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: FunetColorRoles.activeNavFill,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: FunetColorRoles.activeNavBorder,
                      ),
                    ),
                    child: Text(
                      '$pending',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: Row(
            children: [
              for (final f in InvitationFilter.values)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(_filterLabel(f)),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? const FunetEmptyState(
                  title: 'Aucune invitation',
                  message:
                      'Les demandes de message et d’abonnement apparaîtront ici — pas dans Chat.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final inv = items[i];
                    return _InvitationCard(
                      invitation: inv,
                      typeLabel: _typeLabel(inv.type),
                      onAccept: inv.status == MessageInvitationStatus.pending
                          ? () => _accept(inv)
                          : null,
                      onDecline: inv.status == MessageInvitationStatus.pending
                          ? () async {
                              await _repo.decline(inv.id);
                              setState(() {});
                            }
                          : null,
                      onBlock: inv.status == MessageInvitationStatus.pending
                          ? () async {
                              await _repo.block(inv.id);
                              await LocalRelationshipRepository.instance
                                  .block('me', inv.senderId);
                              setState(() {});
                            }
                          : null,
                      onOpenChat: inv.status == MessageInvitationStatus.accepted
                          ? () {
                              ConversationPage.open(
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
                          : null,
                    );
                  },
                ),
        ),
      ],
    );
  }

  String _filterLabel(InvitationFilter f) {
    switch (f) {
      case InvitationFilter.all:
        return 'Toutes';
      case InvitationFilter.messages:
        return 'Messages';
      case InvitationFilter.follows:
        return 'Abonnements';
      case InvitationFilter.friendships:
        return 'Amitiés';
      case InvitationFilter.fusion:
        return 'Fusion';
      case InvitationFilter.recent:
        return 'Récentes';
      case InvitationFilter.pending:
        return 'Non traitées';
    }
  }
}

class _InvitationCard extends StatelessWidget {
  const _InvitationCard({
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
  Widget build(BuildContext context) {
    final inv = invitation;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: FunetColorRoles.neutralSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FunetAvatar(imageUrl: inv.senderAvatar, size: 44),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inv.senderName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      typeLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: FunetColorRoles.activeNavBorder,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                _timeAgo(inv.createdAt),
                style: TextStyle(
                  fontSize: 11,
                  color: FunetColorRoles.tertiaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (inv.firstMessageIsVoice)
            funetInvitationVoicePreview(
              author: inv.senderName,
              avatar: inv.senderAvatar,
              transcript: inv.preview,
              duration: inv.voiceDuration,
            )
          else
            Text(inv.preview),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (onAccept != null)
                FilledButton(
                  onPressed: onAccept,
                  child: const Text('Accepter'),
                ),
              if (onDecline != null)
                OutlinedButton(
                  onPressed: onDecline,
                  child: const Text('Refuser'),
                ),
              if (onBlock != null)
                OutlinedButton(
                  onPressed: onBlock,
                  child: const Text('Bloquer'),
                ),
              TextButton(
                onPressed: () {
                  // Navigation profil soft — id mock.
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
                },
                child: const Text('Voir le profil'),
              ),
              if (onOpenChat != null)
                TextButton(
                  onPressed: onOpenChat,
                  child: const Text('Ouvrir Chat'),
                ),
              IconButton(
                tooltip: 'Signaler',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Signalement enregistré localement (modération mock)',
                      ),
                    ),
                  );
                },
                icon: const FunetIcon(FunetSymbols.shield, size: 18),
              ),
            ],
          ),
        ],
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
