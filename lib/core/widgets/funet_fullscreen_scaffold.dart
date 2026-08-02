import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/theme/funet_icons.dart';

class FunetFullscreenScaffold extends StatelessWidget {
  const FunetFullscreenScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.body,
    this.onBack,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    void handleBack() {
      if (onBack != null) {
        onBack!();
      } else {
        FunetBackNavigation.pop(context);
      }
    }

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        handleBack();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: FunetBackgroundLayer(
          scope: FunetBackgroundScope.settings,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 12, 0),
                  child: Row(
                    children: [
                      FunetBackIconButton(
                        color: FunetColorRoles.neutralIcon,
                        onPressed: onBack,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                subtitle!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: FunetColorRoles.secondaryText,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      ...actions,
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FunetCategoryTile extends StatelessWidget {
  const FunetCategoryTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Icon(icon, color: FunetColorRoles.neutralIcon, size: 26),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                FunetSymbols.chevronRight,
                color: FunetColorRoles.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String formatLikesCount(int likes) {
  if (likes >= 1000000) {
    return '${(likes / 1000000).toStringAsFixed(1)}M likes';
  }
  if (likes >= 1000) {
    return '${(likes / 1000).toStringAsFixed(1)}K likes';
  }
  return '$likes likes';
}
