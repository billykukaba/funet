import 'package:flutter/material.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/features/profile/presentation/user_profile_page.dart';
import 'package:funet/core/settings/data/moi_settings_data.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/theme/funet_icons.dart';

class MePage extends StatelessWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: const FunetBackButton(),
        title: const Text('Moi'),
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
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                child: Text(
                  'Publications · Visibilités · FuText · Discovert · Vidéos',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: FunetColors.cyan.withOpacity(0.85),
                  ),
                ),
              ),
              Expanded(
                child: UserProfilePage(
                  user: MockData.currentUser,
                  showBackButton: false,
                  embedded: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
