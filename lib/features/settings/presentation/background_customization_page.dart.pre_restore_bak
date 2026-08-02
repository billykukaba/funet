import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_background_store.dart';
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
            subtitle: 'Couleur · wallpaper · photo',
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
                    color: FunetColors.gold.withOpacity(0.9),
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
                  'COULEUR DE FOND',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: FunetColors.gold.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _colorSwatches.map((c) {
                    final selected = cfg.solidColor == c;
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
                                ? FunetColors.gold
                                : Colors.white.withOpacity(0.2),
                            width: selected ? 2.5 : 1,
                          ),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: FunetColors.gold.withOpacity(0.4),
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
                  'WALLPAPERS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: FunetColors.gold.withOpacity(0.9),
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
                            color: FunetColors.gold, filled: true)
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
                    backgroundColor: FunetColors.gold.withOpacity(0.22),
                    foregroundColor: FunetColors.gold,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => store.applyToAll(_scope),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: FunetColors.gold,
                    side: BorderSide(color: FunetColors.gold.withOpacity(0.45)),
                  ),
                  child: const Text('Appliquer partout (Home, Chat, Flow…)'),
                ),
                TextButton(
                  onPressed: () => store.reset(_scope),
                  child: Text(
                    'Réinitialiser ${_scopeLabel(_scope)}',
                    style: TextStyle(color: Colors.white.withOpacity(0.6)),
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
          selectedColor: FunetColors.gold.withOpacity(0.25),
          labelStyle: TextStyle(
            color: selected ? FunetColors.gold : FunetColors.white,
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
