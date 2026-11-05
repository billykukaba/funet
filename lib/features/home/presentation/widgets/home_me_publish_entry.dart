import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/widgets/funet_nav_me_avatar.dart';
import 'package:funet/features/me/presentation/me_page.dart';

/// Accès Moi depuis Home — à gauche du bouton Publier.
///
/// Affiche l’avatar profil existant + le label « Vous ».
/// Navigue vers l’onglet principal Moi quand [FunetRootScope] est disponible.
class HomeMePublishEntry extends StatelessWidget {
  const HomeMePublishEntry({super.key});

  /// Index de l’onglet Moi dans la barre principale (voir [FunetRootTabs.me]).
  static const int meTabIndex = 5;

  static Future<void> openMe(BuildContext context) async {
    final scope = FunetRootScope.maybeOf(context);
    if (scope != null) {
      scope.selectTab(meTabIndex);
      return;
    }
    FunetRootNavigation.goMe();
    if (FunetRootScope.maybeOf(context) != null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const MePage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Vous',
      child: InkWell(
        onTap: () => openMe(context),
        borderRadius: BorderRadius.circular(12),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FunetNavMeAvatar(
                size: 26,
                selected: false,
              ),
              SizedBox(height: 3),
              Text(
                'Vous',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: FunetColors.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  height: 1.0,
                  letterSpacing: -0.05,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
