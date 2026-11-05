import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_card.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/features/fusion/presentation/fusion_call_page.dart';

enum FusionMode { vocal, video }

/// Setup Fusion — mode → participants → préflight → Call existant.
///
/// Micro / caméra / réseau restent **simulés** (pas de WebRTC).
class FusionSetupPage extends StatefulWidget {
  const FusionSetupPage({
    super.key,
    this.joinCode,
    this.invitedBy,
    this.title,
  });

  final String? joinCode;
  final String? invitedBy;
  final String? title;

  static void open(
    BuildContext context, {
    String? joinCode,
    String? invitedBy,
    String? title,
  }) {
    openFunetFullscreen(
      context,
      FusionSetupPage(
        joinCode: joinCode,
        invitedBy: invitedBy,
        title: title,
      ),
    );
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
  late final TextEditingController _titleController;
  late final TextEditingController _searchController;
  var _query = '';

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

  bool get _isJoin =>
      widget.joinCode != null && widget.joinCode!.trim().isNotEmpty;

  String get _hostName => FunetCurrentUserStore.instance.user.displayName;

  List<String> get _filteredParticipants {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _participants;
    return _participants.where((n) => n.toLowerCase().contains(q)).toList();
  }

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.title?.trim().isNotEmpty == true
          ? widget.title!.trim()
          : (_isJoin
              ? 'Fusion · ${widget.joinCode}'
              : 'Fusion avec ${_selected.take(2).join(', ')}'),
    );
    _searchController = TextEditingController();
    if (_isJoin) {
      _mode = FusionMode.video;
      _step = 2;
      if (widget.invitedBy != null) {
        _selected
          ..clear()
          ..add(widget.invitedBy!);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _back() {
    if (_step == 0 || (_isJoin && _step == 2)) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() => _step -= 1);
  }

  void _enterCall() {
    final title = _titleController.text.trim().isEmpty
        ? 'Fusion'
        : _titleController.text.trim();
    FusionCallPage.open(
      context,
      mode: _mode ?? FusionMode.video,
      participants: [_hostName, ..._selected],
      title: title,
      joinCode: widget.joinCode,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_step == 0 || _mode == null) {
      return FunetFullscreenScaffold(
        title: 'Créer une Fusion',
        subtitle: 'Étape 1 · Mode',
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Choisissez comment communiquer. Les moteurs audio/vidéo réels '
              'arrivent dans une phase ultérieure — ici, préparation UI uniquement.',
              style: FunetTypography.bodySmall(),
            ),
            const SizedBox(height: 16),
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
        title: 'Participants',
        subtitle: 'Étape 2 · Qui invitez-vous ?',
        onBack: _back,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Mode · ${_mode == FusionMode.vocal ? 'Vocal' : 'Vidéo'}',
                    style: FunetTypography.bodySmall(),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Titre de la Fusion',
                      hintText: 'Ex. Point produit',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Rechercher un contact…',
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Text('Vous (hôte)', style: FunetTypography.labelLarge()),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: FunetAvatar(
                      imageUrl:
                          FunetCurrentUserStore.instance.user.profilePicture,
                      size: FunetAvatarSizes.s,
                    ),
                    title: Text(_hostName),
                    trailing: const FunetIcon(
                      FunetSymbols.checkCircle,
                      color: FunetColorRoles.successState,
                    ),
                  ),
                  if (_selected.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Sélectionnés (${_selected.length})',
                      style: FunetTypography.labelMedium(),
                    ),
                    SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final name in _selected)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: InputChip(
                                avatar: CircleAvatar(
                                  backgroundImage: NetworkImage(
                                    'https://picsum.photos/seed/fusion-$name/200',
                                  ),
                                ),
                                label: Text(name),
                                onDeleted: () => setState(() {
                                  _selected.remove(name);
                                }),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    'Contacts',
                    style: FunetTypography.labelMedium(),
                  ),
                  for (final name in _filteredParticipants)
                    CheckboxListTile(
                      value: _selected.contains(name),
                      contentPadding: EdgeInsets.zero,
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
                onPressed: _selected.isEmpty
                    ? null
                    : () => setState(() => _step = 2),
              ),
            ),
          ],
        ),
      );
    }

    // Étape 3 — préflight (états simulés)
    return FunetFullscreenScaffold(
      title: _isJoin ? 'Rejoindre' : 'Avant d’entrer',
      subtitle: _isJoin
          ? 'Code ${widget.joinCode}'
          : 'Étape 3 · Préparation (simulation)',
      onBack: _back,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FunetCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _titleController.text.trim().isEmpty
                      ? 'Fusion'
                      : _titleController.text.trim(),
                  style: FunetTypography.titleSmall(),
                ),
                const SizedBox(height: 4),
                Text(
                  _isJoin
                      ? 'Invité par ${widget.invitedBy ?? 'un hôte'} · '
                          'créateur à confirmer en salle'
                      : 'Créateur · $_hostName',
                  style: FunetTypography.bodySmall(),
                ),
                Text(
                  '${_selected.length + 1} participants · '
                  '${_mode == FusionMode.vocal ? 'Vocal' : 'Vidéo'}',
                  style: FunetTypography.labelSmall(),
                ),
                if (_isJoin) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Statut · En attente d’entrée',
                    style: FunetTypography.labelSmall(
                      color: FunetColorRoles.warningState,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (!_isJoin)
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Titre',
              ),
            ),
          const SizedBox(height: 12),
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
                    right: 12,
                    bottom: 12,
                    child: Text(
                      _mode == FusionMode.video
                          ? (_camFront
                              ? 'Aperçu caméra (simulé)'
                              : 'Caméra arrière (simulé)')
                          : 'Mode vocal — pas d’aperçu vidéo',
                      style: FunetTypography.labelSmall(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'États micro / caméra / réseau : simulation UI (pas de moteur média).',
            style: FunetTypography.labelSmall(),
          ),
          const SizedBox(height: 12),
          FunetCard(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Micro'),
                  subtitle: Text(
                    _micOk ? 'Activé (simulé)' : 'Coupé (simulé)',
                  ),
                  value: _micOk,
                  onChanged: (v) => setState(() => _micOk = v),
                ),
                if (_mode == FusionMode.video)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Caméra'),
                    subtitle: Text(
                      _camOk ? 'Activée (simulé)' : 'Désactivée (simulé)',
                    ),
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
                    subtitle: Text(_camFront ? 'Avant (simulé)' : 'Arrière (simulé)'),
                    trailing: const FunetIcon(FunetSymbols.videocam),
                    onTap: () => setState(() => _camFront = !_camFront),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text('Participants', style: FunetTypography.labelLarge()),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: FunetAvatar(
                  imageUrl: FunetCurrentUserStore.instance.user.profilePicture,
                  size: FunetAvatarSizes.xs,
                ),
                label: Text(_hostName),
              ),
              for (final name in _selected)
                Chip(
                  avatar: CircleAvatar(
                    backgroundImage: NetworkImage(
                      'https://picsum.photos/seed/fusion-$name/200',
                    ),
                  ),
                  label: Text(name),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Semantics(
            button: true,
            label: 'Entrer dans la Fusion',
            child: FunetButton(
              label: 'Entrer dans la Fusion',
              icon: const FunetIcon(FunetSymbols.fusion, size: 20),
              expanded: true,
              onPressed: _enterCall,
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
