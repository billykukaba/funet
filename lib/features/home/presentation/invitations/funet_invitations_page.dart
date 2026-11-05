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
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/features/chat/presentation/conversation_page.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/features/flow/presentation/funet_fusion_live_prepare_page.dart';
import 'package:funet/features/flow/presentation/funet_fusion_live_session.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';

enum InvitationFilter {
  all,
  messages,
  follows,
  friendships,
  fusion,
  fusionLive,
  recent,
  pending,
}

/// Page Invitations — Home → S’abonner → Invitations
/// et Fusion Lobby → Toutes les invitations (même repository).
class FunetInvitationsPage extends StatefulWidget {
  const FunetInvitationsPage({
    super.key,
    this.embedded = false,
    this.initialFilter = InvitationFilter.pending,
  });

  final bool embedded;
  final InvitationFilter initialFilter;

  @override
  State<FunetInvitationsPage> createState() => _FunetInvitationsPageState();
}

class _FunetInvitationsPageState extends State<FunetInvitationsPage> {
  final _repo = LocalMessageInvitationRepository.instance;
  final _convRepo = LocalConversationRepository.instance;
  late InvitationFilter _filter;
  var _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    _repo.addListener(_refresh);
    _load();
  }

  @override
  void dispose() {
    _repo.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Touche le repository synchrone (seed + lecture).
      _repo.allFor('me');
      await Future<void>.delayed(Duration.zero);
      if (!mounted) return;
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Impossible de charger les invitations.';
      });
    }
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
        return all.where((i) => i.isClassicFusion).toList();
      case InvitationFilter.fusionLive:
        return all.where((i) => i.isFusionLive).toList();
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
      case MessageInvitationType.fusionLive:
        return 'Fusion Live';
    }
  }

  String _statusLabel(MessageInvitationStatus s) {
    switch (s) {
      case MessageInvitationStatus.pending:
        return 'En attente';
      case MessageInvitationStatus.accepted:
        return 'Acceptée';
      case MessageInvitationStatus.declined:
        return 'Refusée';
      case MessageInvitationStatus.blocked:
        return 'Bloquée';
      case MessageInvitationStatus.cancelled:
        return 'Annulée';
      case MessageInvitationStatus.expired:
        return 'Expirée';
    }
  }

  Color _statusColor(MessageInvitationStatus s) {
    switch (s) {
      case MessageInvitationStatus.pending:
        return FunetColorRoles.warningState;
      case MessageInvitationStatus.accepted:
        return FunetColorRoles.successState;
      case MessageInvitationStatus.declined:
      case MessageInvitationStatus.blocked:
      case MessageInvitationStatus.cancelled:
      case MessageInvitationStatus.expired:
        return FunetColorRoles.tertiaryText;
    }
  }

  (String, String) _emptyCopy() {
    switch (_filter) {
      case InvitationFilter.fusion:
        return (
          'Aucune invitation Fusion',
          'Les appels Fusion apparaissent ici. Les Fusion Lives sont dans Flow → Live.',
        );
      case InvitationFilter.fusionLive:
        return (
          'Aucune invitation Fusion Live',
          'L’hôte d’un live déjà commencé peut vous inviter à fusionner votre direct.',
        );
      case InvitationFilter.pending:
        return (
          'Aucune invitation en attente',
          'Les nouvelles demandes apparaîtront ici.',
        );
      case InvitationFilter.messages:
        return (
          'Aucune invitation message',
          'Les demandes de message apparaîtront ici — pas dans Chat.',
        );
      default:
        return (
          'Aucune invitation',
          'Les demandes de message et d’abonnement apparaîtront ici — pas dans Chat.',
        );
    }
  }

  Future<void> _accept(MessageInvitation inv) async {
    late final MessageInvitation updated;
    try {
      updated = await _repo.accept(inv.id);
    } on MessageInvitationTransitionException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Échec de l\'acceptation.');
      return;
    }
    if (updated.type == MessageInvitationType.message) {
      await _convRepo.acceptInvitationAsConversation(updated);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Invitation acceptée — conversation disponible dans Chat',
          ),
        ),
      );
    } else if (updated.type == MessageInvitationType.followRequest) {
      await LocalRelationshipRepository.instance.follow(updated.senderId, 'me');
    } else if (updated.isClassicFusion) {
      if (!mounted) return;
      FusionSetupPage.open(
        context,
        joinCode: updated.fusionJoinCode,
        invitedBy:
            updated.senderName.trim().isEmpty ? null : updated.senderName,
        title: updated.fusionDisplayTitle,
      );
      return;
    } else if (updated.isFusionLive) {
      if (!mounted) return;
      final session =
          FunetFusionLiveSessions.instance.beginFromAccepted(updated);
      FunetFusionLivePreparePage.open(context, sessionId: session.id);
      return;
    }
    if (mounted) setState(() {});
  }

  Future<void> _decline(MessageInvitation inv) async {
    try {
      await _repo.decline(inv.id);
      if (mounted) setState(() {});
    } on MessageInvitationTransitionException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Échec du refus.');
    }
  }

  Future<void> _block(MessageInvitation inv) async {
    try {
      await _repo.block(inv.id);
      await LocalRelationshipRepository.instance.block('me', inv.senderId);
      if (mounted) setState(() {});
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Échec du blocage.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = _buildBody(context);
    if (widget.embedded) return body;

    final isFusionLive = widget.initialFilter == InvitationFilter.fusionLive ||
        _filter == InvitationFilter.fusionLive;
    final isFusion = !isFusionLive &&
        (widget.initialFilter == InvitationFilter.fusion ||
            _filter == InvitationFilter.fusion);
    return FunetFullscreenScaffold(
      title: isFusionLive
          ? 'Invitations Fusion Live'
          : isFusion
              ? 'Invitations Fusion'
              : 'Invitations',
      subtitle: isFusionLive
          ? 'Rejoindre un live déjà commencé · 2 à ${FunetFusionLiveSessions.maxParticipants} personnes'
          : isFusion
              ? 'Appels Fusion'
              : 'Demandes reçues',
      body: body,
    );
  }

  Widget _buildBody(BuildContext context) {
    final items = _items;
    final pending = _repo.pendingCount('me');
    final empty = _emptyCopy();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.embedded)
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
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? FunetEmptyState(
                      title: 'Erreur',
                      message: _error!,
                      icon: FunetSymbols.error,
                      actionLabel: 'Réessayer',
                      onAction: _load,
                    )
                  : items.isEmpty
                      ? FunetEmptyState(
                          title: empty.$1,
                          message: empty.$2,
                          icon: _filter == InvitationFilter.fusion
                              ? FunetSymbols.fusion
                              : FunetSymbols.mail,
                          actionLabel: _filter == InvitationFilter.fusion
                              ? null
                              : null,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final inv = items[i];
                            final pendingStatus =
                                inv.status == MessageInvitationStatus.pending;
                            return _InvitationCard(
                              invitation: inv,
                              typeLabel: _typeLabel(inv.type),
                              statusLabel: _statusLabel(inv.status),
                              statusColor: _statusColor(inv.status),
                              onAccept:
                                  pendingStatus ? () => _accept(inv) : null,
                              onDecline:
                                  pendingStatus ? () => _decline(inv) : null,
                              onBlock:
                                  pendingStatus ? () => _block(inv) : null,
                              onOpenSetup: inv.isClassicFusion &&
                                      inv.status ==
                                          MessageInvitationStatus.accepted
                                  ? () {
                                      FusionSetupPage.open(
                                        context,
                                        joinCode: inv.fusionJoinCode,
                                        invitedBy: inv.senderName
                                                .trim()
                                                .isEmpty
                                            ? null
                                            : inv.senderName,
                                        title: inv.fusionDisplayTitle,
                                      );
                                    }
                                  : null,
                              onOpenLive: inv.isFusionLive &&
                                      inv.status ==
                                          MessageInvitationStatus.accepted
                                  ? () {
                                      final session = FunetFusionLiveSessions
                                          .instance
                                          .beginFromAccepted(inv);
                                      FunetFusionLivePreparePage.open(
                                        context,
                                        sessionId: session.id,
                                      );
                                    }
                                  : null,
                              onOpenChat: inv.status ==
                                          MessageInvitationStatus.accepted &&
                                      inv.type == MessageInvitationType.message
                                  ? () {
                                      ConversationPage.open(
                                        context,
                                        UserProfile(
                                          id: inv.senderId,
                                          username: inv.senderName.isEmpty
                                              ? 'Utilisateur'
                                              : inv.senderName,
                                          bio: '',
                                          profilePicture: inv.senderAvatar,
                                          coverImage: inv.senderAvatar,
                                          followersCount: 0,
                                          likesCount: 0,
                                          country: '',
                                          city: '',
                                          online: false,
                                          messagingPrivacy:
                                              MessagingPrivacy.public,
                                          achievements: const [],
                                          subscriptionType:
                                              SubscriptionType.free,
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
      case InvitationFilter.fusionLive:
        return 'Fusion Live';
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
    required this.statusLabel,
    required this.statusColor,
    this.onAccept,
    this.onDecline,
    this.onBlock,
    this.onOpenChat,
    this.onOpenSetup,
    this.onOpenLive,
  });

  final MessageInvitation invitation;
  final String typeLabel;
  final String statusLabel;
  final Color statusColor;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onBlock;
  final VoidCallback? onOpenChat;
  final VoidCallback? onOpenSetup;
  final VoidCallback? onOpenLive;

  @override
  Widget build(BuildContext context) {
    final inv = invitation;
    final name = inv.senderName.trim().isEmpty ? 'Utilisateur' : inv.senderName;
    final preview = inv.isClassicFusion || inv.isFusionLive
        ? inv.fusionDisplayTitle
        : (inv.preview.trim().isEmpty ? 'Invitation' : inv.preview);
    final code = inv.fusionJoinCode;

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FunetAvatar(
                imageUrl: inv.senderAvatar.isEmpty ? null : inv.senderAvatar,
                size: 44,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      typeLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        color: FunetColorRoles.activeNavBorder,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 11,
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (inv.demonstration)
                      const Text(
                        'Démonstration',
                        style: TextStyle(fontSize: 11, color: Colors.white54),
                      ),
                  ],
                ),
              ),
              Text(
                _timeAgo(inv.createdAt),
                style: const TextStyle(
                  fontSize: 11,
                  color: FunetColorRoles.tertiaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (inv.firstMessageIsVoice)
            funetInvitationVoicePreview(
              author: name,
              avatar: inv.senderAvatar,
              transcript: preview,
              duration: inv.voiceDuration,
            )
          else
            Text(
              preview,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          if (code != null) ...[
            const SizedBox(height: 6),
            Text(
              'Code · $code',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: FunetColorRoles.secondaryText,
              ),
            ),
          ],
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
              if (onOpenSetup != null)
                FilledButton.tonal(
                  onPressed: onOpenSetup,
                  child: const Text('Ouvrir Setup'),
                ),
              if (onOpenLive != null)
                FilledButton.tonal(
                  onPressed: onOpenLive,
                  child: const Text('Reprendre'),
                ),
              TextButton(
                onPressed: () {
                  ProfileNavigation.openUser(
                    context,
                    UserProfile(
                      id: inv.senderId.isEmpty ? 'unknown' : inv.senderId,
                      username: name,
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
    if (d.inMinutes < 1) return 'à l\'instant';
    if (d.inMinutes < 60) return 'il y a ${d.inMinutes} min';
    if (d.inHours < 24) return 'il y a ${d.inHours} h';
    return 'il y a ${d.inDays} j';
  }
}
