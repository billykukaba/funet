import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/omni/omni_human_perception_client.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Contrôle visible des capteurs. Aucune capture n'est lancée ici.
class OmniPerceptionControlPage extends StatefulWidget {
  const OmniPerceptionControlPage({super.key, this.client});

  final OmniHumanPerceptionClient? client;

  static void open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const OmniPerceptionControlPage(),
      ),
    );
  }

  @override
  State<OmniPerceptionControlPage> createState() =>
      _OmniPerceptionControlPageState();
}

class _OmniPerceptionControlPageState extends State<OmniPerceptionControlPage> {
  static const _channels = <String, String>{
    'camera': 'Caméra',
    'microphone': 'Microphone',
    'vital': 'Signaux vitaux',
    'storage': 'Stockage dérivé',
    'screen': 'Écran',
    'writing_insert': 'Insertion d\'écriture',
    'focus_notifications': 'Focus',
  };

  final _consents = <String, String>{
    for (final channel in _channels.keys) channel: 'NOT_REQUESTED',
  };
  String _status = 'Aucun capteur n\'est actif.';
  String _estimate = 'Aucune estimation.';
  var _busy = false;

  OmniHumanPerceptionClient get _client =>
      widget.client ?? const OmniHumanPerceptionClient();

  Future<void> _set(String channel, String state) async {
    setState(() {
      _consents[channel] = state;
      _busy = true;
    });
    final result = await _client.setConsent(
      userId: 'funet',
      channel: channel,
      state: state,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = result['ok'] == false
          ? 'OMNI Core injoignable. Le capteur reste ${ _label(state) } sur cet appareil.'
          : '${_channels[channel]} : ${_label(state)}.';
    });
  }

  Future<void> _sendAuthorizedText() async {
    final body = OmniHumanPerceptionClient.perceiveBody(
      userId: 'funet',
      consents: _consents,
      audio: {
        'transcript': 'bonjour',
        'samples': [0.2, -0.1, 0.2],
      },
    );
    if (!body.containsKey('audio')) {
      setState(() {
        _estimate =
            'Microphone non autorisé. Aucun échantillon n\'a été envoyé.';
      });
      return;
    }
    setState(() => _busy = true);
    final result = await _client.perceive(body);
    if (!mounted) return;
    final fusion = result['fusion'];
    setState(() {
      _busy = false;
      _estimate = fusion is Map
          ? 'Estimation : ${fusion['label']} · confiance ${fusion['confidence']} · incertitude ${fusion['uncertainty']}'
          : 'Réponse OMNI reçue sans estimation émotionnelle.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FunetColors.background,
      appBar: AppBar(
        backgroundColor: FunetColors.background,
        foregroundColor: FunetColors.textPrimary,
        title: const Text('Perception OMNI'),
        leading: IconButton(
          onPressed: () => FunetBackNavigation.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text(
              _status,
              style: const TextStyle(color: FunetColors.textSecondary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Capture appareil : non lancée. Cette page n\'ouvre ni la caméra ni le microphone.',
              style: TextStyle(color: FunetColors.textMuted),
            ),
            const SizedBox(height: 16),
            for (final entry in _channels.entries) ...[
              _SensorRow(
                label: entry.value,
                state: _consents[entry.key] ?? 'NOT_REQUESTED',
                enabled: !_busy,
                onGrant: () => _set(entry.key, 'GRANTED'),
                onDeny: () => _set(entry.key, 'DENIED'),
                onRevoke: () => _set(entry.key, 'REVOKED'),
              ),
              const SizedBox(height: 12),
            ],
            Text(
              _estimate,
              style: const TextStyle(color: FunetColors.textPrimary),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Action(
                  label: 'Essai voix autorisée',
                  onPressed: _busy ? null : _sendAuthorizedText,
                ),
                _Action(
                  label: 'Calm',
                  onPressed: _busy
                      ? null
                      : () => _run('calm', () => _client.calm(userId: 'funet', situation: 'réunion')),
                ),
                _Action(
                  label: 'Performance',
                  onPressed: _busy
                      ? null
                      : () => _run(
                            'performance',
                            () => _client.performance(userId: 'funet', situation: 'présentation'),
                          ),
                ),
                _Action(
                  label: 'Rehearsal',
                  onPressed: _busy
                      ? null
                      : () => _run(
                            'rehearsal',
                            () => _client.rehearsal(userId: 'funet', scenario: 'entretien'),
                          ),
                ),
                _Action(
                  label: 'Oublier l\'état',
                  onPressed: _busy ? null : () => _run('oubli', () => _client.forget('funet')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _run(String name, Future<Map<String, dynamic>> Function() call) async {
    setState(() => _busy = true);
    final result = await call();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _estimate = result['ok'] == false
          ? '$name : OMNI Core injoignable.'
          : '$name préparé. Aucune action système n\'a été exécutée.';
    });
  }

  String _label(String state) {
    switch (state) {
      case 'GRANTED':
        return 'autorisé';
      case 'DENIED':
        return 'refusé';
      case 'REVOKED':
        return 'retiré';
      case 'EXPIRED':
        return 'expiré';
      default:
        return 'non demandé';
    }
  }
}

class _SensorRow extends StatelessWidget {
  const _SensorRow({
    required this.label,
    required this.state,
    required this.enabled,
    required this.onGrant,
    required this.onDeny,
    required this.onRevoke,
  });

  final String label;
  final String state;
  final bool enabled;
  final VoidCallback onGrant;
  final VoidCallback onDeny;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FunetColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FunetColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: FunetColors.textPrimary)),
            const SizedBox(height: 4),
            Text(
              'État : $state',
              style: const TextStyle(color: FunetColors.primary),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _Action(label: 'Autoriser', onPressed: enabled ? onGrant : null),
                _Action(label: 'Refuser', onPressed: enabled ? onDeny : null),
                _Action(label: 'Retirer', onPressed: enabled ? onRevoke : null),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
