import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/core/theme/funet_icons.dart';

class BackgroundCustomizationPage extends StatefulWidget {
  const BackgroundCustomizationPage({
    super.key,
    this.initialScope = FunetBackgroundScope.global,
  });

  final FunetBackgroundScope initialScope;

  static void open(
    BuildContext context, {
    FunetBackgroundScope scope = FunetBackgroundScope.global,
  }) {
    openFunetFullscreen(
      context,
      BackgroundCustomizationPage(initialScope: scope),
    );
  }

  @override
  State<BackgroundCustomizationPage> createState() =>
      _BackgroundCustomizationPageState();
}

class _BackgroundCustomizationPageState
    extends State<BackgroundCustomizationPage> {
  late FunetBackgroundScope _scope;

  static const _colorSwatches = [
    Color(0xFF050505),
    Color(0xFF0D0D12),
    Color(0xFF1A1208),
    Color(0xFF121820),
    Color(0xFF1C1C1C),
    Color(0xFF2A1810),
  ];

  @override
  void initState() {
    super.initState();
    _scope = widget.initialScope;
  }

  Future<void> _pickPhoto() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final bytes = result.files.first.bytes;
    if (bytes == null) return;
    FunetBackgroundStore.instance.setCustomImage(_scope, bytes);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Photo de fond appliquée'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = FunetBackgroundStore.instance;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final cfg = store.configFor(_scope);

        return FunetBackgroundLayer(
          scope: FunetBackgroundScope.settings,
          child: FunetFullscreenScaffold(
            title: 'Fond personnalisé',
            subtitle: 'Couleur · dégradé · image · vidéo',
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                _scopePicker(),
                const SizedBox(height: 20),
                Text(
                  'APERÇU',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: FunetColorRoles.secondaryText,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    height: 140,
                    child: FunetBackgroundLayer(
                      scope: _scope,
                      child: Center(
                        child: Text(
                          _scopeLabel(_scope),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: FunetColors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'COULEUR UNIE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: FunetColorRoles.secondaryText,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _colorSwatches.map((c) {
                    final selected =
                        cfg.kind == FunetBackgroundKind.solid &&
                        cfg.solidColor == c;
                    return GestureDetector(
                      onTap: () => store.setSolidColor(_scope, c),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected
                                ? FunetColorRoles.activeIndicator
                                : FunetColorRoles.neutralBorder,
                            width: selected ? 2.5 : 1,
                          ),
                          boxShadow: selected
                              ? [
                                  const BoxShadow(
                                    color: FunetColorRoles.brandAccentSoft,
                                    blurRadius: 12,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                Text(
                  'DÉGRADÉS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: FunetColorRoles.secondaryText,
                  ),
                ),
                const SizedBox(height: 10),
                ...FunetWallpaperPresets.chatGradients.map((preset) {
                  final label = preset.$1;
                  final colors = preset.$2;
                  final selected = cfg.kind == FunetBackgroundKind.gradient &&
                      cfg.gradientColors != null &&
                      cfg.gradientColors!.length == colors.length &&
                      cfg.gradientColors!.first == colors.first;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: colors,
                        ),
                        border: Border.all(
                          color: selected
                              ? FunetColorRoles.activeIndicator
                              : FunetColorRoles.neutralBorder,
                        ),
                      ),
                    ),
                    title: Text(label),
                    trailing: selected
                        ? const FunetIcon(
                            FunetSymbols.check,
                            color: FunetColorRoles.activeIndicator,
                            filled: true,
                          )
                        : null,
                    onTap: () => store.setGradient(_scope, colors),
                  );
                }),
                const SizedBox(height: 16),
                Text(
                  'IMAGES',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: FunetColorRoles.secondaryText,
                  ),
                ),
                const SizedBox(height: 10),
                ...FunetWallpaperPresets.presets.map((preset) {
                  final label = preset.$1;
                  final url = preset.$2;
                  return ListTile(
                    title: Text(label),
                    trailing: cfg.wallpaperUrl == url
                        ? const FunetIcon(FunetSymbols.check,
                            color: FunetColorRoles.activeIndicator,
                            filled: true)
                        : null,
                    onTap: () => store.setWallpaper(_scope, url),
                  );
                }),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _pickPhoto,
                  icon: const FunetIcon(FunetSymbols.upload),
                  label: const Text('Importer ma photo'),
                  style: FilledButton.styleFrom(
                    backgroundColor: FunetColorRoles.neutralSurfaceStrong,
                    foregroundColor: FunetColorRoles.textPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    store.setVideoUrl(
                      _scope,
                      'funet://future-video-bg',
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Fond vidéo préparé — lecteur branchable prochainement',
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const FunetIcon(FunetSymbols.videocam),
                  label: const Text('Thème vidéo (préparé)'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: FunetColorRoles.textPrimary,
                    side: const BorderSide(
                      color: FunetColorRoles.secondaryOutline,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => store.applyToAll(_scope),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: FunetColorRoles.textPrimary,
                    side: const BorderSide(
                      color: FunetColorRoles.secondaryOutline,
                    ),
                  ),
                  child: const Text('Appliquer partout (Home, Chat, Flow…)'),
                ),
                TextButton(
                  onPressed: () => store.reset(_scope),
                  child: Text(
                    'Réinitialiser ${_scopeLabel(_scope)}',
                    style: const TextStyle(color: FunetColorRoles.tertiaryText),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _scopePicker() {
    return Wrap(
      spacing: 8,
      children: FunetBackgroundScope.values.map((s) {
        final selected = _scope == s;
        return ChoiceChip(
          label: Text(_scopeLabel(s)),
          selected: selected,
          onSelected: (_) => setState(() => _scope = s),
          selectedColor: FunetColorRoles.brandAccentSoft,
          labelStyle: TextStyle(
            color:
                selected ? FunetColorRoles.activeIndicator : FunetColors.white,
          ),
        );
      }).toList(),
    );
  }

  String _scopeLabel(FunetBackgroundScope s) {
    return switch (s) {
      FunetBackgroundScope.global => 'Global',
      FunetBackgroundScope.home => 'Home',
      FunetBackgroundScope.flow => 'Flow',
      FunetBackgroundScope.chat => 'Chat',
      FunetBackgroundScope.fusion => 'Fusion',
      FunetBackgroundScope.profile => 'Profil',
      FunetBackgroundScope.settings => 'Réglages',
    };
  }
}
