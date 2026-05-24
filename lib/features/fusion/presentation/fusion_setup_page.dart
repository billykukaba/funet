import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/features/fusion/presentation/fusion_call_page.dart';

enum FusionMode { vocal, video }

class FusionSetupPage extends StatefulWidget {
  const FusionSetupPage({super.key});

  static void open(BuildContext context) {
    openFunetFullscreen(context, const FusionSetupPage());
  }

  @override
  State<FusionSetupPage> createState() => _FusionSetupPageState();
}

class _FusionSetupPageState extends State<FusionSetupPage> {
  FusionMode? _mode;
  final Set<String> _selected = {'NovaPulse'};

  static const _participants = [
    'SkyRift',
    'OceanRae',
    'Aiko Vibe',
    'Luca Motion',
    'Mila Craft',
    'Billy K.',
  ];

  @override
  Widget build(BuildContext context) {
    if (_mode == null) {
      return FunetFullscreenScaffold(
        title: 'Fusion',
        subtitle: 'Étape 1 · Choisir le mode',
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _ModeCard(
              icon: Icons.mic_none_rounded,
              label: 'Vocal',
              subtitle: 'Appel audio immersif',
              onTap: () => setState(() => _mode = FusionMode.vocal),
            ),
            const SizedBox(height: 12),
            _ModeCard(
              icon: Icons.videocam_outlined,
              label: 'Vidéo',
              subtitle: 'Fusion vidéo multi-participants',
              onTap: () => setState(() => _mode = FusionMode.video),
            ),
          ],
        ),
      );
    }

    return FunetFullscreenScaffold(
      title: 'Fusion',
      subtitle: 'Étape 2 · Participants',
      onBack: () => setState(() => _mode = null),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'Mode: ${_mode == FusionMode.vocal ? 'Vocal' : 'Vidéo'}',
              style: TextStyle(color: FunetColors.cyan.withOpacity(0.9)),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                const Text(
                  'Vous (hôte)',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const ListTile(
                  leading: CircleAvatar(child: Icon(Icons.person)),
                  title: Text('NovaPulse'),
                  trailing: Icon(Icons.check_circle, color: FunetColors.cyan),
                ),
                const SizedBox(height: 8),
                Text(
                  'Abonnés / contacts',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: FunetColors.cyan.withOpacity(0.85),
                  ),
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
            child: FilledButton(
              onPressed: _selected.isEmpty
                  ? null
                  : () => FusionCallPage.open(
                        context,
                        mode: _mode!,
                        participants: ['NovaPulse', ..._selected],
                      ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Démarrer Fusion'),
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
    return Material(
      color: Colors.white.withOpacity(0.05),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(icon, size: 32, color: FunetColors.cyan),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                    Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.55))),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
