import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/omni/omni_creative_client.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Préparation d'un projet créatif. Le rendu pixel reste dans OMNI Core.
class OmniCreativeStudioPage extends StatefulWidget {
  const OmniCreativeStudioPage({super.key, this.client});

  final OmniCreativeClient? client;

  static void open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const OmniCreativeStudioPage(),
      ),
    );
  }

  @override
  State<OmniCreativeStudioPage> createState() => _OmniCreativeStudioPageState();
}

class _OmniCreativeStudioPageState extends State<OmniCreativeStudioPage> {
  final _brief = TextEditingController(text: 'Elle dit bonjour.');
  String _status = 'Aucun rendu. Le modèle vidéo n\'est pas installé.';
  var _busy = false;

  OmniCreativeClient get _client => widget.client ?? const OmniCreativeClient();

  @override
  void dispose() {
    _brief.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final text = _brief.text.trim();
    if (text.isEmpty) {
      setState(() => _status = 'Le brief est vide. Aucun job n\'a été envoyé.');
      return;
    }
    setState(() => _busy = true);
    final project = await _client.createProject(userId: 'funet', brief: text);
    if (!mounted) return;
    if (project['ok'] == false || project['project_id'] == null) {
      setState(() {
        _busy = false;
        _status = 'OMNI Core injoignable. Aucune vidéo n\'a été créée.';
      });
      return;
    }
    final job = await _client.createJob(project['project_id'] as String);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = job['frames_rendered'] == false
          ? 'Plan préparé (${job['status']}). Aucune image n\'a été rendue.'
          : 'Job ${job['status']}.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FunetColors.background,
      appBar: AppBar(
        backgroundColor: FunetColors.background,
        foregroundColor: FunetColors.textPrimary,
        title: const Text('Studio OMNI'),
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
              'Prévisualisation : plan uniquement. Le photoréalisme n\'est pas garanti.',
              style: TextStyle(color: FunetColors.textSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _brief,
              minLines: 3,
              maxLines: 6,
              style: const TextStyle(color: FunetColors.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Brief',
                labelStyle: TextStyle(color: FunetColors.textMuted),
              ),
            ),
            const SizedBox(height: 12),
            Text(_status, style: const TextStyle(color: FunetColors.textPrimary)),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _busy ? null : _create,
              child: const Text('Préparer le plan'),
            ),
          ],
        ),
      ),
    );
  }
}
