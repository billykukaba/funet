import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/widgets/funet_section_chrome.dart';
import 'package:funet/features/channels/channel_navigation.dart';
import 'package:funet/features/me/presentation/widgets/funet_studio_pro_teaser.dart';
import 'package:funet/features/profile/presentation/user_profile_page.dart';
import 'package:funet/features/store/presentation/store_page.dart';

class MePage extends StatelessWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FunetCurrentUserStore.instance,
      builder: (context, _) {
        final user = FunetCurrentUserStore.instance.user;
        return Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            leading: const FunetBackButton(),
            title: Text('Moi', style: FunetTypography.titleMedium()),
            toolbarHeight: 52,
            actions: [
              IconButton(
                onPressed: () => StorePage.open(context),
                icon: const FunetIcon(FunetSymbols.storefront),
                tooltip: 'Paramètres',
              ),
            ],
          ),
          body: FunetBackgroundLayer(
            scope: FunetBackgroundScope.profile,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
                    child: Text(
                      'Votre espace créateur — publications, visibilités et identité.',
                      textAlign: TextAlign.center,
                      style: FunetTypography.labelSmall(
                        color: FunetColorRoles.secondaryText,
                      ),
                    ),
                  ),
                  const FunetHairline(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                    child: Material(
                      color: Colors.transparent,
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        tileColor: Colors.white.withValues(alpha: 0.04),
                        leading: const FunetIcon(
                          FunetSymbols.storefront,
                          color: FunetColorRoles.neutralIcon,
                        ),
                        title: const Text('Paramètres'),
                        subtitle: const Text('Centre de paramètres FUNET'),
                        trailing: FunetIcon(
                          FunetSymbols.chevronRight,
                          color: Colors.white.withValues(alpha: 0.35),
                        ),
                        onTap: () => StorePage.open(context),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                    child: Material(
                      color: Colors.transparent,
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        tileColor: Colors.white.withValues(alpha: 0.04),
                        leading: const FunetIcon(
                          FunetSymbols.badge,
                          color: FunetColorRoles.neutralIcon,
                        ),
                        title: const Text('Mes Chaînes'),
                        subtitle: const Text(
                          'Raccourci — aussi via Paramètres → Gestion des Chaînes',
                        ),
                        trailing: FunetIcon(
                          FunetSymbols.chevronRight,
                          color: Colors.white.withValues(alpha: 0.35),
                        ),
                        onTap: () => ChannelNavigation.openMyChannels(context),
                      ),
                    ),
                  ),
                  const FunetStudioProTeaser(),
                  Expanded(
                    child: UserProfilePage(
                      user: user,
                      showBackButton: false,
                      embedded: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
