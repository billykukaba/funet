import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/settings/funet_setting_leaf_page.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/settings/funet_settings_design.dart';
import 'package:funet/core/settings/funet_settings_store.dart';

class FunetSettingDetailPage extends StatelessWidget {
  const FunetSettingDetailPage({
    super.key,
    required this.title,
    required this.description,
    required this.options,
    this.icon,
    this.iconColor,
  });

  final String title;
  final String description;
  final List<FunetSettingOption> options;

  /// Icône / couleur de l'entrée parente (cohérence visuelle).
  final IconData? icon;
  final Color? iconColor;

  static void open(
    BuildContext context, {
    required String title,
    required String description,
    required List<FunetSettingOption> options,
    IconData? icon,
    Color? iconColor,
  }) {
    openFunetFullscreen(
      context,
      FunetSettingDetailPage(
        title: title,
        description: description,
        options: options,
        icon: icon,
        iconColor: iconColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FunetSettingsStore.instance,
      builder: (context, _) {
        return FunetSettingsScaffold(
          header: FunetSettingsHeader(
            title: title,
            subtitle: description,
            onBack: () => FunetBackNavigation.pop(context),
          ),
          body: options.isEmpty
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: Text(
                    description,
                    style: const TextStyle(
                      color: FunetSettingsColors.subtitle,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                )
              : FunetSettingsAppear(
                  child: FunetSettingsSection(
                    children: [
                      for (final option in options) _optionTile(context, option),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _optionTile(BuildContext context, FunetSettingOption option) {
    final store = FunetSettingsStore.instance;
    final key = FunetSettingLeafPage.storageKey(title, option.label);
    final color = iconColor ?? FunetSettingsColors.funetBlue;
    void openLeaf() => FunetSettingLeafPage.open(
          context,
          parentTitle: title,
          option: option,
        );

    switch (option.type) {
      case FunetSettingControlType.toggle:
        final value = store.toggle(key, defaultValue: option.defaultOn);
        return FunetSettingsTile(
          icon: Icons.toggle_on_outlined,
          iconColor: color,
          title: option.label,
          subtitle: option.subtitle,
          trailing: FunetSettingsSwitch(
            value: value,
            onChanged: (v) => store.setToggle(key, v),
          ),
          onTap: () => store.setToggle(key, !value),
        );
      case FunetSettingControlType.choice:
        final choices = option.choices ?? const <String>[];
        final selected = store.choice(
          key,
          defaultValue: option.defaultChoice ??
              (choices.isNotEmpty ? choices.first : ''),
        );
        return FunetSettingsTile(
          icon: Icons.tune_rounded,
          iconColor: color,
          title: option.label,
          subtitle: option.subtitle,
          trailing: FunetSettingsValue(value: selected),
          onTap: openLeaf,
        );
      case FunetSettingControlType.action:
        return FunetSettingsTile(
          icon: Icons.bolt_rounded,
          iconColor: color,
          title: option.label,
          subtitle: option.subtitle,
          onTap: openLeaf,
        );
      case FunetSettingControlType.navigation:
        return FunetSettingsTile(
          icon: icon ?? Icons.arrow_forward_rounded,
          iconColor: color,
          title: option.label,
          subtitle: option.subtitle,
          onTap: openLeaf,
        );
    }
  }
}
