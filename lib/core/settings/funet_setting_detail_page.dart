import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/settings/funet_setting_leaf_page.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';

class FunetSettingDetailPage extends StatelessWidget {
  const FunetSettingDetailPage({
    super.key,
    required this.title,
    required this.description,
    required this.options,
  });

  final String title;
  final String description;
  final List<FunetSettingOption> options;

  static void open(
    BuildContext context, {
    required String title,
    required String description,
    required List<FunetSettingOption> options,
  }) {
    openFunetFullscreen(
      context,
      FunetSettingDetailPage(
        title: title,
        description: description,
        options: options,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FunetFullscreenScaffold(
      title: title,
      subtitle: description,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          for (final option in options)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: FunetColorRoles.neutralBorderSubtle,
                ),
              ),
              child: ListTile(
                title: Text(option.label),
                subtitle: option.subtitle != null
                    ? Text(
                        option.subtitle!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.5),
                        ),
                      )
                    : null,
                trailing: Icon(
                  FunetSymbols.chevronRight,
                  color: Colors.white.withOpacity(0.35),
                ),
                onTap: () => FunetSettingLeafPage.open(
                  context,
                  parentTitle: title,
                  option: option,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
