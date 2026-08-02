import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/settings/funet_settings_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';

class FunetSettingLeafPage extends StatelessWidget {
  const FunetSettingLeafPage({
    super.key,
    required this.parentTitle,
    required this.option,
  });

  final String parentTitle;
  final FunetSettingOption option;

  static void open(
    BuildContext context, {
    required String parentTitle,
    required FunetSettingOption option,
  }) {
    openFunetFullscreen(
      context,
      FunetSettingLeafPage(parentTitle: parentTitle, option: option),
    );
  }

  String get _storageKey => '$parentTitle::${option.label}';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FunetSettingsStore.instance,
      builder: (context, _) {
        return FunetFullscreenScaffold(
          title: option.label,
          subtitle: option.subtitle ?? parentTitle,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              if (option.type == FunetSettingControlType.toggle)
                _toggleBody()
              else if (option.type == FunetSettingControlType.choice)
                _choiceBody()
              else if (option.type == FunetSettingControlType.action)
                _actionBody(context)
              else
                _infoBody(),
              const SizedBox(height: 20),
              Text(
                'FUNET · $parentTitle',
                style: TextStyle(
                  fontSize: 12,
                  color: FunetColorRoles.tertiaryText,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _toggleBody() {
    final store = FunetSettingsStore.instance;
    final value = store.toggle(_storageKey, defaultValue: option.defaultOn);
    return _glassCard(
      child: SwitchListTile(
        title: Text(option.label),
        subtitle: option.subtitle != null
            ? Text(
                option.subtitle!,
                style: TextStyle(color: Colors.white.withOpacity(0.55)),
              )
            : null,
        value: value,
        activeColor: FunetColorRoles.activeIndicator,
        onChanged: (v) => store.setToggle(_storageKey, v),
      ),
    );
  }

  Widget _choiceBody() {
    final store = FunetSettingsStore.instance;
    final choices = option.choices ?? [];
    final selected = store.choice(
      _storageKey,
      defaultValue:
          option.defaultChoice ?? (choices.isNotEmpty ? choices.first : ''),
    );

    return Column(
      children: [
        for (final c in choices)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _glassCard(
              child: RadioListTile<String>(
                title: Text(c),
                value: c,
                groupValue: selected,
                activeColor: FunetColorRoles.activeIndicator,
                onChanged: (v) {
                  if (v != null) store.setChoice(_storageKey, v);
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _actionBody(BuildContext context) {
    return _glassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (option.subtitle != null)
              Text(
                option.subtitle!,
                style: TextStyle(color: Colors.white.withOpacity(0.65)),
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      option.actionLabel ?? '${option.label} · effectué',
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: FunetColorRoles.primaryAction,
                foregroundColor: FunetColorRoles.onPrimaryAction,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(option.actionLabel ?? 'Confirmer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoBody() {
    return _glassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          option.subtitle ??
              'Réglage actif pour $parentTitle. Les options avancées seront synchronisées avec votre compte FUNET.',
          style: TextStyle(
            height: 1.45,
            color: Colors.white.withOpacity(0.72),
          ),
        ),
      ),
    );
  }

  Widget _glassCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
      ),
      child: child,
    );
  }
}
