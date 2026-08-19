import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_card.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/features/fusion/presentation/fusion_call_page.dart';

enum FusionMode { vocal, video }

class FusionSetupPage extends StatefulWidget {
  const FusionSetupPage({super.key, this.joinCode});

  final String? joinCode;

  static void open(BuildContext context, {String? joinCode}) {
    openFunetFullscreen(context, FusionSetupPage(joinCode: joinCode));
  }

  @override
  State<FusionSetupPage> createState() => _FusionSetupPageState();
}

class _FusionSetupPageState extends State<FusionSetupPage> {
  FusionMode? _mode;
  var _step = 0; // 0 mode · 1 participants · 2 preflight
  final Set<String> _selected = {'SkyRift', 'OceanRae'};
  var _micOk = true;
  var _camOk = true;
  var _netQuality = 0.82;
  var _camFront = true;

  static const _participants = [
    'SkyRift',
    'OceanRae',
    'Aiko Vibe',
    'Luca Motion',
    'Mila Craft',
    'Billy K.',
    'Kai Storm',
    'Lina Orbit',
    'Rex Pulse',
    'Maya Drift',
    'Jon Vale',
    'Iris Moon',
    'Theo Bright',
    'Sam Cove',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.joinCode != null && widget.joinCode!.isNotEmpty) {
      _mode = FusionMode.video;
      _step = 2;
    }
  }

  void _back() {
    if (_step == 0) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() => _step -= 1);
  }

  @override
  Widget build(BuildContext context) {
    if (_step == 0 || _mode == null) {
      return FunetFullscreenScaffold(
        title: 'Fusion',
        subtitle: 'Étape 1 · Mode',
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.joinCode != null) ...[
              FunetCard(
                child: Text(
                  'Code : ${widget.joinCode}',
                  style: FunetTypography.labelLarge(),
                ),
              ),
              const SizedBox(height: 12),
            ],
            _ModeCard(
              icon: FunetSymbols.micNone,
              label: 'Vocal',
              subtitle: 'Appel audio immersif',
              onTap: () => setState(() {
                _mode = FusionMode.vocal;
                _step = 1;
              }),
            ),
            const SizedBox(height: 12),
            _ModeCard(
              icon: FunetSymbols.videocam,
              label: 'Vidéo',
              subtitle: 'Fusion vidéo multi-participants',
              onTap: () => setState(() {
                _mode = FusionMode.video;
                _step = 1;
              }),
            ),
          ],
        ),
      );
    }

    if (_step == 1) {
      return FunetFullscreenScaffold(
        title: 'Fusion',
        subtitle: 'Étape 2 · Participants',
        onBack: _back,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Mode: ${_mode == FusionMode.vocal ? 'Vocal' : 'Vidéo'}',
                style: FunetTypography.bodySmall(),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Text('Vous (hôte)', style: FunetTypography.labelLarge()),
                  const ListTile(
                    leading:
                        CircleAvatar(child: FunetIcon(FunetSymbols.person)),
                    title: Text('NovaPulse'),
                    trailing: FunetIcon(
                      FunetSymbols.checkCircle,
                      color: FunetColorRoles.successState,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Abonnés / contacts',
                    style: FunetTypography.labelMedium(),
                  ),
                  for (final name in _participants)
                    CheckboxListTile(
                      value: _selected.contains(name),
                      onChanged: (v) => setState(() {
                        if (v == true) {
                          _selected.add(name);
                        } else {
                          _selected.remove(name);
                        }
                      }),
                      title: Text(name),
                      secondary: CircleAvatar(
                        backgroundImage: NetworkImage(
                          'https://picsum.photos/seed/fusion-$name/200',
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FunetButton(
                label: 'Continuer',
                expanded: true,
                onPressed:
                    _selected.isEmpty ? null : () => setState(() => _step = 2),
              ),
            ),
          ],
        ),
      );
    }

    // Étape 3 — pré-vol premium
    return FunetFullscreenScaffold(
      title: 'Avant d’entrer',
      subtitle: 'Étape 3 · Caméra, micro, réseau',
      onBack: _back,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Container(
              decoration: FunetSurfaces.panelDecoration(
                radius: BorderRadius.circular(18),
                elevated: true,
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_mode == FusionMode.video && _camOk)
                    Image.network(
                      'https://picsum.photos/seed/fusion-preview/800/500',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const ColoredBox(
                        color: Color(0xFF12151A),
                      ),
                    )
                  else
                    ColoredBox(
                      color: const Color(0xFF12151A),
                      child: Center(
                        child: FunetIcon(
                          _mode == FusionMode.video
                              ? FunetSymbols.videocamOff
                              : FunetSymbols.mic,
                          size: 42,
                          color: FunetColorRoles.neutralIcon,
                        ),
                      ),
                    ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Text(
                      _camFront ? 'Caméra avant' : 'Caméra arrière',
                      style: FunetTypography.labelSmall(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FunetCard(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Micro'),
                  subtitle: Text(_micOk ? 'Test OK' : 'Problème détecté'),
                  value: _micOk,
                  onChanged: (v) => setState(() => _micOk = v),
                ),
                if (_mode == FusionMode.video)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Caméra'),
                    subtitle:
                        Text(_camOk ? 'Aperçu actif' : 'Caméra désactivée'),
                    value: _camOk,
                    onChanged: (v) => setState(() => _camOk = v),
                  ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Qualité réseau'),
                  subtitle: LinearProgressIndicator(
                    value: _netQuality,
                    backgroundColor: FunetColorRoles.neutralSurfaceStrong,
                    color: _netQuality > 0.6
                        ? FunetColorRoles.successState
                        : FunetColorRoles.warningState,
                  ),
                  trailing: Text('${(_netQuality * 100).round()} %'),
                  onTap: () => setState(() {
                    _netQuality = _netQuality > 0.7 ? 0.45 : 0.88;
                  }),
                ),
                if (_mode == FusionMode.video)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Caméra'),
                    subtitle: Text(_camFront ? 'Avant' : 'Arrière'),
                    trailing: const FunetIcon(FunetSymbols.videocam),
                    onTap: () => setState(() => _camFront = !_camFront),
                  ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Microphone'),
                  subtitle: Text(_micOk ? 'Activé' : 'Coupé'),
                  secondary: FunetIcon(
                    _micOk ? FunetSymbols.mic : FunetSymbols.micOff,
                  ),
                  value: _micOk,
                  onChanged: (v) => setState(() => _micOk = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FunetButton(
            label: 'Entrer dans la Fusion',
            icon: const FunetIcon(FunetSymbols.fusion, size: 20),
            expanded: true,
            onPressed: () => FusionCallPage.open(
              context,
              mode: _mode!,
              participants: ['NovaPulse', ..._selected],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FunetCard(
      pressable: true,
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          FunetIcon(icon, size: 32, color: FunetColorRoles.neutralIcon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: FunetTypography.titleSmall()),
                Text(subtitle, style: FunetTypography.bodySmall()),
              ],
            ),
          ),
          const FunetIcon(
            FunetSymbols.chevronRight,
            color: FunetColorRoles.textMuted,
          ),
        ],
      ),
    );
  }
}
