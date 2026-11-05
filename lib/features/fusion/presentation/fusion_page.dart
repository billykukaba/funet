import 'package:flutter/material.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/settings/data/fusion_settings_data.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_breakpoints.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_card.dart';
import 'package:funet/core/widgets/funet_section_chrome.dart';
import 'package:funet/features/flow/presentation/funet_fusion_live_prepare_page.dart';
import 'package:funet/features/flow/presentation/funet_fusion_live_session.dart';
import 'package:funet/features/fusion/fusion_ui_bridge.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';
import 'package:funet/features/fusion/presentation/widgets/fusion_hero_illustration.dart';
import 'package:funet/features/home/presentation/invitations/funet_invitations_page.dart';
import 'package:funet/omni/agents/fusion/fusion_engine.dart';

/// Lobby Fusion — entrée centrale : créer, rejoindre, invitations, historique.
class FusionPage extends StatefulWidget {
  const FusionPage({super.key});

  @override
  State<FusionPage> createState() => _FusionPageState();
}

class _FusionPageState extends State<FusionPage> {
  late final FunetLiveFusionBridge _bridge;
  final _invitations = LocalMessageInvitationRepository.instance;

  @override
  void initState() {
    super.initState();
    _bridge = FunetLiveFusionBridge();
    FusionBridgeHost.live = _bridge;
    _invitations.addListener(_onInvites);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bridge.attachContext(context);
  }

  @override
  void dispose() {
    _invitations.removeListener(_onInvites);
    if (identical(FusionBridgeHost.live, _bridge)) {
      FusionBridgeHost.live = null;
    }
    super.dispose();
  }

  void _onInvites() {
    if (mounted) setState(() {});
  }

  List<MessageInvitation> get _pendingFusion =>
      _invitations.pendingFor('me').where((i) => i.isClassicFusion).toList();

  @override
  Widget build(BuildContext context) {
    final compact = FunetBreakpoints.isPhone(context);
    final pad = FunetBreakpoints.pageHorizontalPadding(context);
    final pending = _pendingFusion;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: const FunetBackButton(),
        title: Text('Fusion', style: FunetTypography.titleMedium()),
        toolbarHeight: 52,
        actions: [
          IconButton(
            onPressed: () => openFusionSettings(context),
            icon: const FunetIcon(FunetSymbols.tune),
            tooltip: 'Paramètres Fusion',
          ),
          IconButton(
            onPressed: () => FunetInteractions.openSearch(
              context,
              scope: FunetSearchScope.fusion,
            ),
            icon: const FunetIcon(FunetSymbols.search),
            tooltip: 'Rechercher',
          ),
        ],
      ),
      body: FunetBackgroundLayer(
        scope: FunetBackgroundScope.fusion,
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.fromLTRB(pad, 8, pad, 24),
            children: [
              FunetCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FunetIcon(
                      FunetSymbols.fusion,
                      color: FunetColorRoles.activeIndicator,
                      filled: true,
                      size: 28,
                    ),
                    const SizedBox(width: FunetSpacing.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Espace de communication & collaboration',
                            style: FunetTypography.titleSmall(),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Créez ou rejoignez une Fusion — vocal ou vidéo — '
                            'puis préparez micro, caméra et participants avant d’entrer.',
                            style: FunetTypography.bodySmall(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: compact ? 12 : 16),
              SizedBox(
                height: compact ? 120 : 160,
                child: const FusionHeroIllustration(),
              ),
              const SizedBox(height: FunetSpacing.l),
              Semantics(
                button: true,
                label: 'Créer une Fusion',
                child: FunetButton(
                  label: 'Créer une Fusion',
                  icon: const FunetIcon(FunetSymbols.fusion, size: 20),
                  onPressed: () => FusionSetupPage.open(context),
                  expanded: true,
                ),
              ),
              const SizedBox(height: FunetSpacing.m),
              Semantics(
                button: true,
                label: 'Rejoindre une Fusion',
                child: FunetButton(
                  label: 'Rejoindre une Fusion',
                  icon: const FunetIcon(FunetSymbols.personAdd, size: 20),
                  variant: FunetButtonVariant.outline,
                  onPressed: () => _showJoinSheet(context),
                  expanded: true,
                ),
              ),
              if (pending.isNotEmpty) ...[
                const SizedBox(height: FunetSpacing.l),
                const FunetSectionHeader(
                  title: 'Invitations Fusion',
                  padding: EdgeInsets.only(bottom: 8),
                ),
                for (final inv in pending)
                  _InvitationTile(
                    invitation: inv,
                    onAccept: () async {
                      try {
                        final updated = await _invitations.accept(inv.id);
                        if (!context.mounted) return;
                        if (updated.isFusionLive) {
                          final session = FunetFusionLiveSessions.instance
                              .beginFromAccepted(updated);
                          FunetFusionLivePreparePage.open(
                            context,
                            sessionId: session.id,
                          );
                          return;
                        }
                        FusionSetupPage.open(
                          context,
                          joinCode: updated.fusionJoinCode,
                          invitedBy: updated.senderName.trim().isEmpty
                              ? null
                              : updated.senderName,
                          title: updated.fusionDisplayTitle,
                        );
                      } on MessageInvitationTransitionException catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.message)),
                        );
                      }
                    },
                    onDecline: () async {
                      await _invitations.decline(inv.id);
                    },
                    onOpenAll: () => openFunetFullscreen(
                      context,
                      const FunetInvitationsPage(
                        initialFilter: InvitationFilter.fusion,
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: FunetSpacing.l),
              const FunetSectionHeader(
                title: 'Plus',
                padding: EdgeInsets.only(bottom: 8),
              ),
              _HubAction(
                icon: FunetSymbols.event,
                title: 'Programmer',
                subtitle: 'Planifier une Fusion (démo)',
                onTap: () => _showScheduleSheet(context),
              ),
              _HubAction(
                icon: FunetSymbols.history,
                title: 'Récentes',
                subtitle: 'Dernières sessions (démo)',
                onTap: () => _showHistorySheet(context),
              ),
              _HubAction(
                icon: FunetSymbols.mail,
                title: 'Toutes les invitations',
                subtitle: pending.isEmpty
                    ? 'Demandes Fusion reçues'
                    : '${pending.length} en attente',
                onTap: () => openFunetFullscreen(
                  context,
                  const FunetInvitationsPage(
                    initialFilter: InvitationFilter.fusion,
                  ),
                ),
              ),
              const SizedBox(height: FunetSpacing.l),
              Text(
                'Limites · Mobile 7 participants · Desktop 15',
                textAlign: TextAlign.center,
                style: FunetTypography.labelSmall(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  static Future<void> _showJoinSheet(BuildContext context) async {
    final controller = TextEditingController();
    String? code;
    try {
      code = await showModalBottomSheet<String>(
        context: context,
        backgroundColor: FunetColorRoles.surfaceElevated,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              16 + MediaQuery.viewInsetsOf(ctx).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Rejoindre une Fusion',
                  style: FunetTypography.titleMedium(),
                ),
                const SizedBox(height: 8),
                Text(
                  'Entrez le code partagé par l’hôte.',
                  style: FunetTypography.bodySmall(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  autofocus: true,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    hintText: 'Code (ex. FUS-4821)',
                  ),
                  onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
                ),
                const SizedBox(height: 14),
                FunetButton(
                  label: 'Continuer',
                  expanded: true,
                  onPressed: () => Navigator.pop(ctx, controller.text.trim()),
                ),
              ],
            ),
          );
        },
      );
    } finally {
      controller.dispose();
    }
    if (!context.mounted || code == null || code.isEmpty) return;
    FusionSetupPage.open(context, joinCode: code);
  }

  static void _showScheduleSheet(BuildContext context) {
    var when = 'Demain · 19:00';
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: FunetColorRoles.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Programmer une Fusion',
                      style: FunetTypography.titleMedium(),
                    ),
                    const SizedBox(height: 12),
                    for (final slot in const [
                      'Aujourd’hui · 21:00',
                      'Demain · 19:00',
                      'Samedi · 16:30',
                    ])
                      RadioListTile<String>(
                        value: slot,
                        groupValue: when,
                        onChanged: (v) => setLocal(() => when = v ?? when),
                        title: Text(slot),
                        contentPadding: EdgeInsets.zero,
                      ),
                    const SizedBox(height: 8),
                    FunetButton(
                      label: 'Confirmer',
                      expanded: true,
                      onPressed: () {
                        Navigator.pop(ctx);
                        _snack(
                          context,
                          'Fusion programmée · $when (démo).',
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static void _showHistorySheet(BuildContext context) {
    const items = [
      ('Fusion vidéo · 4 pers.', 'Hier · 28 min'),
      ('Fusion vocale · 2 pers.', 'Lun · 12 min'),
      ('Fusion vidéo · 7 pers.', 'Sam · 45 min'),
    ];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: FunetColorRoles.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: Text('Récentes', style: FunetTypography.titleMedium()),
              ),
              for (final item in items)
                ListTile(
                  leading: FunetIcon(
                    FunetSymbols.history,
                    color: FunetColorRoles.neutralIcon,
                  ),
                  title: Text(item.$1),
                  subtitle: Text(item.$2),
                  trailing: TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      FusionSetupPage.open(context);
                    },
                    child: const Text('Relancer'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _InvitationTile extends StatelessWidget {
  const _InvitationTile({
    required this.invitation,
    required this.onAccept,
    required this.onDecline,
    required this.onOpenAll,
  });

  final MessageInvitation invitation;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback onOpenAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FunetCard(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                FunetAvatar(
                  imageUrl: invitation.senderAvatar,
                  size: FunetAvatarSizes.s,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        invitation.senderName,
                        style: FunetTypography.labelLarge(),
                      ),
                      Text(
                        invitation.preview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: FunetTypography.bodySmall(),
                      ),
                      Text(
                        'En attente',
                        style: FunetTypography.labelSmall(
                          color: FunetColorRoles.warningState,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FunetButton(
                    label: 'Accepter',
                    compact: true,
                    onPressed: onAccept,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FunetButton(
                    label: 'Refuser',
                    compact: true,
                    variant: FunetButtonVariant.outline,
                    onPressed: onDecline,
                  ),
                ),
                IconButton(
                  tooltip: 'Voir toutes',
                  onPressed: onOpenAll,
                  icon: const FunetIcon(FunetSymbols.chevronRight),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HubAction extends StatelessWidget {
  const _HubAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FunetCard(
        pressable: true,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: FunetSurfaces.panelDecoration(
                radius: BorderRadius.circular(12),
              ),
              child: Center(
                child: FunetIcon(icon, color: FunetColorRoles.neutralIcon),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: FunetTypography.labelLarge()),
                  Text(subtitle, style: FunetTypography.labelSmall()),
                ],
              ),
            ),
            const FunetIcon(
              FunetSymbols.chevronRight,
              color: FunetColorRoles.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
