import 'package:flutter/material.dart';
import 'package:funet/core/data/home_mock_data.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/widgets/funet_card.dart';
import 'package:funet/core/widgets/funet_empty_state.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';
import 'package:funet/features/home/presentation/alerts/funet_alert_session.dart';

class AlertesFullscreen {
  const AlertesFullscreen._();

  static void open(BuildContext context) {
    openFunetFullscreen(context, const AlertesEmbeddedView(asRoute: true));
  }
}

/// Contenu Alertes — embarqué sous la barre Home, ou en route fullscreen.
class AlertesEmbeddedView extends StatefulWidget {
  const AlertesEmbeddedView({
    super.key,
    this.asRoute = false,
    @visibleForTesting this.notificationsOverride,
  });

  final bool asRoute;

  /// Source de test uniquement — production utilise [HomeMockData.notifications].
  @visibleForTesting
  final List<FunetNotification>? notificationsOverride;

  @override
  State<AlertesEmbeddedView> createState() => _AlertesEmbeddedViewState();
}

class _AlertesEmbeddedViewState extends State<AlertesEmbeddedView> {
  AlertCategory? _filter;
  final _invites = LocalMessageInvitationRepository.instance;
  final _reads = FunetAlertSession.instance;

  List<FunetNotification> get _notifications => _reads.dedupe(
        widget.notificationsOverride ?? HomeMockData.notifications,
      );

  List<MessageInvitation> get _fusionCalls {
    if (widget.notificationsOverride != null) return const [];
    return _invites
        .pendingFor('me')
        .where((invite) => invite.isClassicFusion)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _invites.addListener(_onInvites);
    _reads.addListener(_onInvites);
  }

  @override
  void dispose() {
    _invites.removeListener(_onInvites);
    _reads.removeListener(_onInvites);
    super.dispose();
  }

  void _onInvites() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final grouped = <AlertCategory, List<FunetNotification>>{};
    for (final n in _notifications) {
      if (_filter != null && n.category != _filter) continue;
      grouped.putIfAbsent(n.category, () => []).add(n);
    }

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: _AlertesHeaderAccent(),
        ),
        SizedBox(
          height: 48,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _FilterChip(
                  key: const Key('alertes-filter-tout'),
                  label: 'Tout',
                  selected: _filter == null,
                  onTap: () => setState(() => _filter = null),
                ),
                for (final category in AlertCategory.values)
                  _FilterChip(
                    key: Key('alertes-filter-${category.name}'),
                    label: HomeMockData.alertCategoryLabel(category),
                    selected: _filter == category,
                    onTap: () => setState(() => _filter = category),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: grouped.isEmpty && (_filter != null || _fusionCalls.isEmpty)
              ? KeyedSubtree(
                  key: const Key('alertes-empty'),
                  child: FunetEmptyState(
                    title: 'Aucune alerte',
                    message: _filter == null
                        ? 'Tes alertes FUNET s’afficheront ici.'
                        : 'Aucune alerte dans « ${HomeMockData.alertCategoryLabel(_filter!)} ».',
                    icon: FunetSymbols.notifications,
                    compact: true,
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  children: [
                    if (_filter == null && _fusionCalls.isNotEmpty) ...[
                      const _SectionHeader(title: 'Appels Fusion'),
                      for (final invite in _fusionCalls)
                        _FusionCallAlert(invitation: invite),
                      const SizedBox(height: 12),
                    ],
                    for (final category in grouped.keys) ...[
                      _SectionHeader(
                        title: HomeMockData.alertCategoryLabel(category),
                      ),
                      for (final notification in grouped[category]!)
                        _NotificationTile(
                          notification: notification,
                          read: _reads.isRead(notification),
                          onOpen: () => _open(notification),
                        ),
                      const SizedBox(height: 12),
                    ],
                    if (_filter == null &&
                        widget.notificationsOverride == null &&
                        _notifications.isNotEmpty)
                      _OmniHintCard(
                        hint: _reads.hintFor(_notifications),
                      ),
                  ],
                ),
        ),
      ],
    );

    if (!widget.asRoute) return content;

    return FunetFullscreenScaffold(
      title: 'Alertes',
      subtitle: 'Centre de notifications FUNET',
      body: content,
    );
  }

  void _open(FunetNotification notification) {
    _reads.markRead(notification.stableId, _notifications);
    final actor = notification.actorUsername?.trim();
    if (actor == null || actor.isEmpty || !mounted) return;
    ProfileNavigation.openUsername(context, actor);
  }
}

/// Accent cyan local — n’altère pas [FunetFullscreenScaffold].
class _AlertesHeaderAccent extends StatelessWidget {
  const _AlertesHeaderAccent();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        height: 2,
        width: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(2),
          gradient: LinearGradient(
            colors: [
              FunetColorRoles.activeIndicator,
              FunetColorRoles.activeIndicator.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = FunetMotion.duration(context, FunetMotion.standard);
    final curve = FunetMotion.curve(context);

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(FunetRadii.pill),
            child: AnimatedContainer(
              duration: duration,
              curve: curve,
              constraints: const BoxConstraints(minHeight: 40, minWidth: 44),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(FunetRadii.pill),
                color: selected
                    ? FunetColorRoles.brandAccentSoft
                    : FunetSurfaces.translucent,
                border: Border.all(
                  color: selected
                      ? FunetColorRoles.activeIndicator.withValues(alpha: 0.55)
                      : FunetSurfaces.hairline,
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: selected
                      ? FunetColorRoles.activeIndicator
                      : FunetColorRoles.textSecondary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  fontSize: 13,
                  height: 1.1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 6),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 14,
            decoration: BoxDecoration(
              color: FunetColorRoles.activeIndicator.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.7,
                color: FunetColorRoles.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.read,
    required this.onOpen,
  });

  final FunetNotification notification;
  final bool read;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final important = notification.omniImportant;
    final radius = FunetRadius.cardBorder;
    final icon = alertCategoryIcon(notification.category);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FunetGlassSurface(
        borderRadius: radius,
        blur: 8,
        padding: EdgeInsets.zero,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: Key('alertes-tile-${notification.stableId}'),
            onTap: onOpen,
            borderRadius: radius,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: important
                    ? Border.all(
                        color: FunetColorRoles.activeIndicator
                            .withValues(alpha: 0.28),
                      )
                    : null,
              ),
              child: Opacity(
                opacity: read ? 0.62 : 1,
                child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CategoryGlyph(
                      icon: icon,
                      emphasized: important && !read,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            notification.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                              height: 1.2,
                              color: FunetColorRoles.textPrimary,
                              letterSpacing: important ? 0.1 : 0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            notification.body,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: FunetColorRoles.textSecondary,
                              fontSize: 13,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          notification.timeAgo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: FunetColorRoles.textMuted,
                          ),
                        ),
                        if (!read) ...[
                          const SizedBox(height: 8),
                          Container(
                            key: Key('alertes-unread-${notification.stableId}'),
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: FunetColorRoles.activeIndicator,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OmniHintCard extends StatelessWidget {
  const _OmniHintCard({required this.hint});

  final FunetAlertOmniHint hint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: DecoratedBox(
        key: const Key('funet-alert-omni-hint'),
        decoration: BoxDecoration(
          color: FunetColorRoles.neutralSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Suggestion locale',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: FunetColorRoles.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                hint.message,
                style: const TextStyle(
                  color: FunetColorRoles.textSecondary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryGlyph extends StatelessWidget {
  const _CategoryGlyph({
    required this.icon,
    required this.emphasized,
  });

  final IconData icon;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: FunetSurfaces.translucentStrong,
        border: Border.all(
          color: emphasized
              ? FunetColorRoles.activeIndicator.withValues(alpha: 0.5)
              : FunetSurfaces.hairline,
        ),
      ),
      child: Center(
        child: FunetIcon(
          icon,
          size: 20,
          color: emphasized
              ? FunetColorRoles.activeIndicator
              : FunetColorRoles.neutralIcon,
        ),
      ),
    );
  }
}

class _FusionCallAlert extends StatelessWidget {
  const _FusionCallAlert({required this.invitation});

  final MessageInvitation invitation;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FunetCard(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          title: Text(invitation.senderName),
          subtitle: Text(invitation.fusionDisplayTitle),
          trailing: FilledButton(
            onPressed: () async {
              final updated = await LocalMessageInvitationRepository.instance
                  .accept(invitation.id);
              if (!context.mounted) return;
              FusionSetupPage.open(
                context,
                joinCode: updated.fusionJoinCode,
                invitedBy: updated.senderName,
                title: updated.fusionDisplayTitle,
              );
            },
            child: const Text('Accepter'),
          ),
        ),
      ),
    );
  }
}

/// Icônes par catégorie — alignées sur `alertes_sheet.dart` (sans le modifier).
@visibleForTesting
IconData alertCategoryIcon(AlertCategory category) {
  switch (category) {
    case AlertCategory.likes:
      return FunetSymbols.favorite;
    case AlertCategory.comments:
      return FunetSymbols.chatBubble;
    case AlertCategory.follows:
      return FunetSymbols.personAdd;
    case AlertCategory.liveAnnouncements:
      return FunetSymbols.sensors;
    case AlertCategory.discovertEvents:
      return FunetSymbols.event;
    case AlertCategory.mentions:
      return FunetSymbols.alternateEmail;
    case AlertCategory.messages:
      return FunetSymbols.send;
  }
}
