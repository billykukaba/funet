import 'package:flutter/material.dart';
import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/notifications/funet_activity_badge_store.dart';
import 'package:funet/core/social/relationship_models.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_empty_state.dart';
import 'package:funet/core/widgets/funet_error_state.dart';
import 'package:funet/core/widgets/funet_flow_bubble.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/core/widgets/funet_loader.dart';
import 'package:funet/core/widgets/funet_skeleton.dart';
import 'package:funet/features/chat/presentation/conversation_page.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';

enum InvitationFilter {
  all,
  messages,
  follows,
  friendships,
  fusion,
  recent,
  pending,
}

/// Page Invitations — Home / Fusion.
///
/// En mode route (`embedded: false`) : toujours un [FunetFullscreenScaffold]
/// (Material + contraintes) — jamais un Column nu (cause de l’écran rouge).
class FunetInvitationsPage extends StatefulWidget {
  const FunetInvitationsPage({
    super.key,
    this.embedded = false,
    this.initialFilter = InvitationFilter.pending,
  });

  final bool embedded;
  final InvitationFilter initialFilter;

  /// Ouverture fullscreen sûre (Scaffold + filtre optionnel).
  static void open(
    BuildContext context, {
    InvitationFilter initialFilter = InvitationFilter.pending,
  }) {
    openFunetFullscreen(
      context,
      FunetInvitationsPage(initialFilter: initialFilter),
    );
  }

  @override
  State<FunetInvitationsPage> createState() => _FunetInvitationsPageState();
}

class _FunetInvitationsPageState extends State<FunetInvitationsPage> {
  final _repo = LocalMessageInvitationRepository.instance;
  final _convRepo = LocalConversationRepository.instance;
  late InvitationFilter _filter;
  var _loading = true;
  var _loadError = false;
  final Set<String> _busyIds = {};

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    _repo.addListener(_refresh);
    FunetActivityBadgeStore.instance.clear(FunetActivityBadge.invitations);
    if (_filter == InvitationFilter.fusion) {
      FunetActivityBadgeStore.instance.clear(FunetActivityBadge.fusion);
    }
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    setState(() {
      _loading = true;
      _loadError = false;
    });
    try {
      // Mock local — court délai pour état Loading réel.
      await Future<void>.delayed(const Duration(milliseconds: 180));
      if (!mounted) return;
      _repo.markAllSeenFor('me', type: _filterType);
      FunetActivityBadgeStore.instance.syncInvitations();
      setState(() => _loading = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = true;
      });
    }
  }

  MessageInvitationType? get _filterType {
    switch (_filter) {
      case InvitationFilter.fusion:
        return MessageInvitationType.fusion;
      case InvitationFilter.messages:
        return MessageInvitationType.message;
      case InvitationFilter.follows:
        return MessageInvitationType.followRequest;
      case InvitationFilter.friendships:
        return MessageInvitationType.friendship;
      default:
        return null;
    }
  }

  @override
  void dispose() {
    _repo.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  /// Toujours trié `createdAt` décroissant (récent → ancien).
  List<MessageInvitation> get _items {
    final all = _repo.allFor('me');
    List<MessageInvitation> filtered;
    switch (_filter) {
      case InvitationFilter.all:
        filtered = all;
        break;
      case InvitationFilter.pending:
        filtered = all
            .where((i) => i.status == MessageInvitationStatus.pending)
            .toList();
        break;
      case InvitationFilter.messages:
        filtered =
            all.where((i) => i.type == MessageInvitationType.message).toList();
        break;
      case InvitationFilter.follows:
        filtered = all
            .where((i) => i.type == MessageInvitationType.followRequest)
            .toList();
        break;
      case InvitationFilter.friendships:
        filtered = all
            .where((i) => i.type == MessageInvitationType.friendship)
            .toList();
        break;
      case InvitationFilter.fusion:
        filtered =
            all.where((i) => i.type == MessageInvitationType.fusion).toList();
        break;
      case InvitationFilter.recent:
        filtered = all.take(10).toList();
        break;
    }
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered;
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
    if (_busyIds.contains(inv.id)) return;
    setState(() => _busyIds.add(inv.id));
    try {
      await _repo.accept(inv.id);
      FunetActivityBadgeStore.instance.syncInvitations();
      if (!mounted) return;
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
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${inv.senderName} suit désormais votre compte'),
          ),
        );
      } else if (inv.type == MessageInvitationType.friendship) {
        await LocalRelationshipRepository.instance.follow(inv.senderId, 'me');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demande d’amitié acceptée')),
        );
      } else if (inv.type == MessageInvitationType.fusion) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fusion avec ${inv.senderName} acceptée'),
            action: SnackBarAction(
              label: 'Ouvrir',
              onPressed: () => FusionSetupPage.open(
                context,
                joinCode: 'FUS-${inv.senderId.toUpperCase()}',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busyIds.remove(inv.id));
      }
    }
  }

  Future<void> _decline(MessageInvitation inv) async {
    if (_busyIds.contains(inv.id)) return;
    setState(() => _busyIds.add(inv.id));
    try {
      await _repo.decline(inv.id);
      FunetActivityBadgeStore.instance.syncInvitations();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invitation refusée')),
      );
    } finally {
      if (mounted) setState(() => _busyIds.remove(inv.id));
    }
  }

  Widget _body() {
    if (_loading) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: const [
          FunetPublicationSkeleton(),
          SizedBox(height: 12),
          FunetPublicationSkeleton(),
        ],
      );
    }
    if (_loadError) {
      return FunetErrorState(
        title: 'Impossible de charger les invitations',
        message: 'Vérifiez votre connexion puis réessayez.',
        onRetry: _bootstrap,
      );
    }

    final items = _items;
    if (items.isEmpty) {
      final fusionOnly = _filter == InvitationFilter.fusion;
      return FunetEmptyState(
        title: fusionOnly ? 'Aucune invitation Fusion' : 'Aucune invitation',
        message: fusionOnly
            ? 'Vous n’avez aucune invitation Fusion pour le moment.'
            : 'Les demandes de message et d’abonnement apparaîtront ici — pas dans Chat.',
        icon: fusionOnly ? FunetSymbols.fusion : FunetSymbols.mail,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final inv = items[i];
        final busy = _busyIds.contains(inv.id);
        final pending = inv.status == MessageInvitationStatus.pending;
        return _InvitationCard(
          invitation: inv,
          typeLabel: _typeLabel(inv.type),
          busy: busy,
          onAccept: pending && !busy ? () => _accept(inv) : null,
          onDecline: pending && !busy ? () => _decline(inv) : null,
          onBlock: pending && !busy
              ? () async {
                  if (_busyIds.contains(inv.id)) return;
                  setState(() => _busyIds.add(inv.id));
                  try {
                    await _repo.block(inv.id);
                    await LocalRelationshipRepository.instance
                        .block('me', inv.senderId);
                    FunetActivityBadgeStore.instance.syncInvitations();
                  } finally {
                    if (mounted) setState(() => _busyIds.remove(inv.id));
                  }
                }
              : null,
          onOpenChat: inv.status == MessageInvitationStatus.accepted &&
                  inv.type == MessageInvitationType.message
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
              : inv.status == MessageInvitationStatus.accepted &&
                      inv.type == MessageInvitationType.fusion
                  ? () => FusionSetupPage.open(context)
                  : null,
        );
      },
    );
  }

  Widget _filtersAndBody() {
    final pending = _repo.pendingCount('me');
    final filters = widget.initialFilter == InvitationFilter.fusion
        ? const [
            InvitationFilter.fusion,
            InvitationFilter.pending,
            InvitationFilter.all,
          ]
        : InvitationFilter.values;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.embedded)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: Row(
              children: [
                if (pending > 0) ...[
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
                      '$pending en attente',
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
              for (final f in filters)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(_filterLabel(f)),
                    selected: _filter == f,
                    onSelected: (_) {
                      setState(() => _filter = f);
                      _repo.markAllSeenFor('me', type: _filterType);
                      if (f == InvitationFilter.fusion) {
                        FunetActivityBadgeStore.instance
                            .clear(FunetActivityBadge.fusion);
                      }
                      FunetActivityBadgeStore.instance.syncInvitations();
                    },
                  ),
                ),
            ],
          ),
        ),
        Expanded(child: _body()),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Embarqué (Home → Abonner) : parent fournit déjà Scaffold / hauteur.
    if (widget.embedded) {
      return _filtersAndBody();
    }
    // Route fullscreen : Scaffold obligatoire (évite l’écran rouge Material).
    return FunetFullscreenScaffold(
      title: widget.initialFilter == InvitationFilter.fusion
          ? 'Invitations Fusion'
          : 'Invitations',
      body: _filtersAndBody(),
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
    this.busy = false,
    this.onAccept,
    this.onDecline,
    this.onBlock,
    this.onOpenChat,
  });

  final MessageInvitation invitation;
  final String typeLabel;
  final bool busy;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onBlock;
  final VoidCallback? onOpenChat;

  @override
  Widget build(BuildContext context) {
    final inv = invitation;
    final unread = !inv.seen && inv.status == MessageInvitationStatus.pending;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: FunetColorRoles.neutralSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: unread
              ? FunetColorRoles.activeNavBorder
              : FunetColorRoles.neutralBorderSubtle,
          width: unread ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stack(
                children: [
                  FunetAvatar(imageUrl: inv.senderAvatar, size: 44),
                  if (unread)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE53935),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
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
                    const SizedBox(height: 2),
                    Text(
                      _formatDateTime(inv.createdAt),
                      style: TextStyle(
                        fontSize: 11,
                        color: FunetColorRoles.tertiaryText,
                      ),
                    ),
                  ],
                ),
              ),
              if (busy)
                const FunetLoader.compact(),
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
                  child: const Text('Ouvrir'),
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

  /// Date/heure lisible (pas un tri texte — affichage uniquement).
  String _formatDateTime(DateTime t) {
    final local = t.toLocal();
    final dd = local.day.toString().padLeft(2, '0');
    final mm = local.month.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    final now = DateTime.now();
    final sameDay = local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    if (sameDay) return 'Aujourd’hui · $hh:$min';
    return '$dd/$mm/${local.year} · $hh:$min';
  }
}
