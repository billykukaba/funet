import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/omni/omni_sovereign_client.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Suivi d'une mission. La page affiche l'état renvoyé, elle ne l'invente pas.
class OmniMissionPage extends StatefulWidget {
  const OmniMissionPage({super.key, this.client});

  final OmniSovereignClient? client;

  static void open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const OmniMissionPage(),
      ),
    );
  }

  @override
  State<OmniMissionPage> createState() => _OmniMissionPageState();
}

class _OmniMissionPageState extends State<OmniMissionPage> {
  final _goal = TextEditingController(text: 'Prépare le dossier.');
  String _status = 'Aucune mission en cours.';
  var _busy = false;

  @override
  void dispose() {
    _goal.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final goal = _goal.text.trim();
    if (goal.isEmpty) {
      setState(() => _status = 'Objectif vide. Rien n\'a été envoyé.');
      return;
    }
    setState(() => _busy = true);
    final result = await (widget.client ?? const OmniSovereignClient()).startMission(
      userId: 'funet',
      goal: goal,
    );
    if (!mounted) return;
    final text = result['final_result'] is Map ? result['final_result']['text'] : null;
    setState(() {
      _busy = false;
      _status = result['ok'] == false
          ? 'OMNI Core injoignable. Aucune action n\'a été faite.'
          : '${result['state'] ?? 'inconnu'} — ${text ?? 'Réponse reçue.'}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FunetColors.background,
      appBar: AppBar(
        backgroundColor: FunetColors.background,
        foregroundColor: FunetColors.textPrimary,
        title: const Text('Missions OMNI'),
        leading: IconButton(
          onPressed: () => FunetBackNavigation.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Une mission externe attend une permission. Cette page ne publie rien.',
              style: TextStyle(color: FunetColors.textSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _goal,
              style: const TextStyle(color: FunetColors.textPrimary),
              decoration: const InputDecoration(labelText: 'Objectif'),
            ),
            const SizedBox(height: 12),
            Text(_status, style: const TextStyle(color: FunetColors.textPrimary)),
            const SizedBox(height: 12),
            TextButton(onPressed: _busy ? null : _start, child: const Text('Lancer la mission')),
          ],
        ),
      ),
    );
  }
}
