import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/settings/funet_settings_design.dart';
import 'package:funet/core/settings/funet_settings_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';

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

  /// Clé de persistance [FunetSettingsStore] d'une option.
  static String storageKey(String parentTitle, String optionLabel) =>
      '$parentTitle::$optionLabel';

  String get _storageKey => storageKey(parentTitle, option.label);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FunetSettingsStore.instance,
      builder: (context, _) {
        return FunetSettingsScaffold(
          header: FunetSettingsHeader(
            title: option.label,
            subtitle: option.subtitle ?? parentTitle,
            onBack: () => FunetBackNavigation.pop(context),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FunetSettingsAppear(
                child: switch (option.type) {
                  FunetSettingControlType.toggle => _toggleBody(),
                  FunetSettingControlType.choice => _choiceBody(),
                  FunetSettingControlType.action => _actionBody(context),
                  FunetSettingControlType.navigation => _infoBody(),
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'FUNET · $parentTitle',
                  style: const TextStyle(
                    fontSize: 12,
                    color: FunetSettingsColors.subtitle,
                  ),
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
    return FunetSettingsSection(
      children: [
        FunetSettingsTile(
          icon: Icons.toggle_on_outlined,
          iconColor: FunetSettingsColors.funetBlue,
          title: option.label,
          subtitle: option.subtitle,
          trailing: FunetSettingsSwitch(
            value: value,
            onChanged: (v) => store.setToggle(_storageKey, v),
          ),
          onTap: () => store.setToggle(_storageKey, !value),
        ),
      ],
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

    return FunetSettingsSection(
      children: [
        for (final c in choices)
          _ChoiceRow(
            label: c,
            selected: c == selected,
            onTap: () => store.setChoice(_storageKey, c),
          ),
      ],
    );
  }

  Widget _actionBody(BuildContext context) {
    return FunetSettingsSection(
      children: [
        Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (option.subtitle != null) ...[
                Text(
                  option.subtitle!,
                  style: const TextStyle(
                    color: FunetSettingsColors.subtitle,
                    fontSize: 13.5,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 16),
              ],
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
      ],
    );
  }

  Widget _infoBody() {
    return FunetSettingsSection(
      children: [
        Padding(
          padding: const EdgeInsets.all(18),
          child: Text(
            option.subtitle ??
                'Réglage actif pour $parentTitle. Les options avancées seront synchronisées avec votre compte FUNET.',
            style: const TextStyle(
              height: 1.45,
              fontSize: 14,
              color: FunetSettingsColors.title,
            ),
          ),
        ),
      ],
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: FunetSettingsColors.title,
                        fontSize: 15.5,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                  AnimatedOpacity(
                    opacity: selected ? 1 : 0,
                    duration: const Duration(milliseconds: 160),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 22,
                      color: FunetSettingsColors.funetBlue,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
