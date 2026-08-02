import 'package:flutter/material.dart';
import 'package:funet/core/settings/funet_setting_detail_page.dart';
import 'package:funet/core/settings/funet_setting_models.dart';

/// Legacy entry — forwards to [FunetSettingDetailPage].
class StoreSettingPage {
  StoreSettingPage._();

  static void open(
    BuildContext context, {
    required String title,
    required String description,
    required List<String> options,
  }) {
    FunetSettingDetailPage.open(
      context,
      title: title,
      description: description,
      options: [
        for (final o in options)
          FunetSettingOption(
              label: o, type: FunetSettingControlType.navigation),
      ],
    );
  }
}
