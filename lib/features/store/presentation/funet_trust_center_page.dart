import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_semantic_icon_colors.dart';

/// Centre de confiance — transparence métriques & Premium.
class FunetTrustCenterPage extends StatelessWidget {
  const FunetTrustCenterPage({super.key});

  static void open(BuildContext context) {
    pushFunetPage(context, const FunetTrustCenterPage());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FunetColors.background,
      appBar: AppBar(
        title: const Text('Centre de confiance'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _TrustTile(
            icon: FunetSymbols.visibility,
            color: FunetSemanticIconColors.security,
            title: 'Vues réelles',
            body:
                'Les vues comptent uniquement après une consultation réelle. '
                'Elles ne s’achètent pas.',
          ),
          _TrustTile(
            icon: FunetSymbols.favorite,
            color: FunetSemanticIconColors.like,
            title: 'Likes et réactions réels',
            body:
                'Chaque like vient d’un utilisateur authentifié. '
                'Aucun pack de likes n’est proposé.',
          ),
          _TrustTile(
            icon: FunetSymbols.workspacePremium,
            color: FunetSemanticIconColors.premium,
            title: 'Un seul produit payant',
            body:
                'FUNET Premium à 10 USD. Aucune vue, like, abonné ou classement '
                'n’est vendu séparément.',
          ),
          _TrustTile(
            icon: FunetSymbols.shield,
            color: FunetSemanticIconColors.security,
            title: 'Signalements examinés',
            body:
                'Les comportements suspects et les métriques artificielles '
                'sont limités et journalisés.',
          ),
        ],
      ),
    );
  }
}

class _TrustTile extends StatelessWidget {
  const _TrustTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FunetColorRoles.neutralSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FunetIcon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: TextStyle(
                    color: FunetColorRoles.secondaryText,
                    height: 1.35,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
