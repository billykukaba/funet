import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/features/flow/presentation/live_fusion_page.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';

enum FusionInviteStatus {
  host,
  pending,
  accepted,
  declined,
  connected,
}

class FusionInvitee {
  const FusionInvitee({
    required this.name,
    required this.status,
  });

  final String name;
  final FusionInviteStatus status;

  FusionInvitee copyWith({FusionInviteStatus? status}) =>
      FusionInvitee(name: name, status: status ?? this.status);
}

/// Studio de préparation Fusion Live — expérience premium avant le direct.
class FusionLiveSetupPage extends StatefulWidget {
  const FusionLiveSetupPage({super.key});

  static const maxMobile = 7;
  static const maxDesktop = 15;

  static void open(BuildContext context) {
    openFunetFullscreen(context, const FusionLiveSetupPage());
  }

  @override
  State<FusionLiveSetupPage> createState() => _FusionLiveSetupPageState();
}

class _FusionLiveSetupPageState extends State<FusionLiveSetupPage>
    with SingleTickerProviderStateMixin {
  var _micOn = true;
  var _camOn = true;
  var _starting = false;
  late final AnimationController _pulse;

  final List<FusionInvitee> _invitees = [
    const FusionInvitee(name: 'Vous', status: FusionInviteStatus.host),
  ];

  static const _directory = [
    'Neville',
    'Sarah',
    'Mike',
    'Emma',
    'David',
    'Lisa',
    'Aiko Vibe',
    'Luca Motion',
    'Mila Craft',
    'Kai Storm',
  ];

  int _maxFor(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= 700
        ? FusionLiveSetupPage.maxDesktop
        : FusionLiveSetupPage.maxMobile;
  }

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  String _statusLabel(FusionInviteStatus s) => switch (s) {
        FusionInviteStatus.host => 'Hôte',
        FusionInviteStatus.pending => 'Invitation envoyée',
        FusionInviteStatus.accepted => 'Accepté',
        FusionInviteStatus.declined => 'Refusé',
        FusionInviteStatus.connected => 'Connecté',
      };

  Color _statusColor(FusionInviteStatus s) => switch (s) {
        FusionInviteStatus.host => FunetColorRoles.activeIndicator,
        FusionInviteStatus.pending => FunetColorRoles.warningState,
        FusionInviteStatus.accepted => FunetColorRoles.successState,
        FusionInviteStatus.declined => FunetColorRoles.destructiveAction,
        FusionInviteStatus.connected => FunetColorRoles.successState,
      };

  Future<void> _invite() async {
    final max = _maxFor(context);
    if (_invitees.length >= max) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fusion complète · $max participants max'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final available = _directory
        .where((n) => !_invitees.any((i) => i.name == n))
        .toList();
    if (available.isEmpty) return;

    final picked = await showFunetSheet<String>(
      context,
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FunetSheetHeader(
              title: 'Inviter',
              subtitle: 'Participants Fusion Live',
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final name in available)
                    ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(
                          'https://picsum.photos/seed/fusion-$name/120',
                        ),
                      ),
                      title: Text(name),
                      onTap: () => Navigator.pop(context, name),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (picked == null || !mounted) return;
    setState(() {
      _invitees.add(
        FusionInvitee(name: picked, status: FusionInviteStatus.pending),
      );
    });
    // Simulation acceptation après court délai.
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() {
        final i = _invitees.indexWhere((e) => e.name == picked);
        if (i >= 0) {
          _invitees[i] =
              _invitees[i].copyWith(status: FusionInviteStatus.accepted);
        }
      });
    });
  }

  Future<void> _start() async {
    if (_starting) return;
    setState(() => _starting = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final names = _invitees
        .where((e) =>
            e.status == FusionInviteStatus.host ||
            e.status == FusionInviteStatus.accepted ||
            e.status == FusionInviteStatus.connected)
        .map((e) => e.name)
        .toList();
    await Navigator.of(context).pushReplacement(
      FunetFullscreenRoute(
        page: LiveFusionPage(
          participants: names.isEmpty ? const ['Vous'] : names,
          micOn: _micOn,
          camOn: _camOn,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final max = _maxFor(context);
    final full = _invitees.length >= max;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0C10),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => FunetBackNavigation.pop(context),
                    icon: const FunetIcon(FunetSymbols.arrowBack),
                  ),
                  Expanded(
                    child: Text(
                      'Créer une Fusion Live',
                      style: FunetTypography.titleLarge().copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text(
                    'Studio de diffusion',
                    style: FunetTypography.labelSmall(
                      color: FunetColorRoles.tertiaryText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AspectRatio(
                    aspectRatio: 16 / 10,
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (context, _) {
                        return DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: FunetColorRoles.liveState
                                    .withOpacity(0.08 + 0.06 * _pulse.value),
                                blurRadius: 28,
                                spreadRadius: -6,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (_camOn)
                                  Image.network(
                                    'https://picsum.photos/seed/fusion-live-preview/960/600',
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const ColoredBox(
                                      color: Color(0xFF12161C),
                                    ),
                                  )
                                else
                                  ColoredBox(
                                    color: const Color(0xFF12161C),
                                    child: Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const FunetIcon(
                                            FunetSymbols.videocamOff,
                                            size: 36,
                                            color: FunetColorRoles.neutralIcon,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Caméra désactivée',
                                            style: FunetTypography.labelMedium(),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  left: 12,
                                  top: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.5),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Aperçu',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.9),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 12,
                                  bottom: 12,
                                  child: Text(
                                    'Votre Live',
                                    style: FunetTypography.labelLarge(
                                      color: Colors.white,
                                    ).copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Inviter des participants',
                          style: FunetTypography.labelLarge().copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      FunetPressable(
                        onTap: full ? null : _invite,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: full
                                ? FunetColorRoles.neutralSurface
                                : FunetColorRoles.brandAccentSoft,
                            borderRadius:
                                BorderRadius.circular(FunetRadius.capsule),
                            border: Border.all(
                              color: full
                                  ? FunetColorRoles.neutralBorderSubtle
                                  : FunetColorRoles.activeIndicator
                                      .withOpacity(0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FunetIcon(
                                FunetSymbols.add,
                                size: 16,
                                color: full
                                    ? FunetColorRoles.tertiaryText
                                    : FunetColorRoles.activeIndicator,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Ajouter',
                                style: FunetTypography.labelMedium(
                                  color: full
                                      ? FunetColorRoles.tertiaryText
                                      : FunetColorRoles.activeIndicator,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (full) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Fusion complète · $max participants max',
                      style: FunetTypography.labelSmall(
                        color: FunetColorRoles.warningState,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    'Participants',
                    style: FunetTypography.labelMedium(
                      color: FunetColorRoles.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final p in _invitees)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: FunetSurfaces.panelDecoration(
                          radius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundImage: NetworkImage(
                                'https://picsum.photos/seed/fusion-${p.name}/120',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style: FunetTypography.labelLarge(),
                                  ),
                                  Text(
                                    _statusLabel(p.status),
                                    style: FunetTypography.labelSmall(
                                      color: _statusColor(p.status),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _PrepToggle(
                          label: 'Microphone',
                          on: _micOn,
                          iconOn: FunetSymbols.mic,
                          iconOff: FunetSymbols.micOff,
                          onTap: () => setState(() => _micOn = !_micOn),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _PrepToggle(
                          label: 'Caméra',
                          on: _camOn,
                          iconOn: FunetSymbols.videocam,
                          iconOff: FunetSymbols.videocamOff,
                          onTap: () => setState(() => _camOn = !_camOn),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const FunetIcon(
                      FunetSymbols.settings,
                      color: FunetColorRoles.neutralIcon,
                    ),
                    title: Text(
                      'Paramètres',
                      style: FunetTypography.labelLarge(),
                    ),
                    subtitle: Text(
                      'Qualité · disposition · confidentialité',
                      style: FunetTypography.labelSmall(),
                    ),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Paramètres Fusion Live'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  FunetButton(
                    label: _starting
                        ? 'Préparation…'
                        : 'Démarrer la Fusion Live',
                    icon: _starting
                        ? null
                        : const FunetIcon(FunetSymbols.live, size: 20),
                    expanded: true,
                    onPressed: _starting ? null : _start,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrepToggle extends StatelessWidget {
  const _PrepToggle({
    required this.label,
    required this.on,
    required this.iconOn,
    required this.iconOff,
    required this.onTap,
  });

  final String label;
  final bool on;
  final IconData iconOn;
  final IconData iconOff;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FunetPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: FunetMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: on
              ? FunetColorRoles.brandAccentSoft
              : FunetColorRoles.neutralSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: on
                ? FunetColorRoles.activeIndicator.withOpacity(0.35)
                : FunetColorRoles.neutralBorderSubtle,
          ),
        ),
        child: Row(
          children: [
            FunetIcon(
              on ? iconOn : iconOff,
              color: on
                  ? FunetColorRoles.activeIndicator
                  : FunetColorRoles.neutralIcon,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: FunetTypography.labelMedium()),
                  Text(
                    on ? 'ON' : 'OFF',
                    style: FunetTypography.labelSmall(
                      color: on
                          ? FunetColorRoles.activeIndicator
                          : FunetColorRoles.tertiaryText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
