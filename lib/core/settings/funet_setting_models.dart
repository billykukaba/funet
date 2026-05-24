import 'package:flutter/material.dart';

enum FunetSettingControlType { navigation, toggle, choice, action }

class FunetSettingOption {
  const FunetSettingOption({
    required this.label,
    this.subtitle,
    this.type = FunetSettingControlType.navigation,
    this.choices,
    this.defaultOn = false,
    this.defaultChoice,
    this.actionLabel,
  });

  final String label;
  final String? subtitle;
  final FunetSettingControlType type;
  final List<String>? choices;
  final bool defaultOn;
  final String? defaultChoice;
  final String? actionLabel;
}

class FunetSettingItem {
  const FunetSettingItem({
    required this.icon,
    required this.label,
    required this.description,
    required this.options,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String description;
  final List<FunetSettingOption> options;
  final void Function(BuildContext context)? onTap;
}

class FunetSettingSection {
  const FunetSettingSection({
    required this.title,
    required this.items,
  });

  final String title;
  final List<FunetSettingItem> items;
}

class FunetSettingsHubConfig {
  const FunetSettingsHubConfig({
    required this.featureTitle,
    required this.featureSubtitle,
    required this.featureIcon,
    required this.sections,
    this.badge,
  });

  final String featureTitle;
  final String featureSubtitle;
  final IconData featureIcon;
  final String? badge;
  final List<FunetSettingSection> sections;
}
