import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/settings/data/moi_settings_data.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/widgets/funet_section_chrome.dart';
import 'package:funet/features/me/presentation/widgets/funet_studio_pro_teaser.dart';
import 'package:funet/features/profile/presentation/user_profile_page.dart';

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
                onPressed: () => openMoiSettings(context),
                icon: const FunetIcon(FunetSymbols.settings),
                tooltip: 'Paramètres Moi',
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
