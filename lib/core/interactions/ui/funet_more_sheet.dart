import 'package:flutter/material.dart';
import 'package:funet/core/interactions/discovert_favorites_store.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';

void showFunetMoreSheet(
  BuildContext context, {
  required FunetContentTarget target,
}) {
  showFunetSheet(
    context,
    child: _FunetMoreSheet(target: target),
  );
}

class _FunetMoreSheet extends StatefulWidget {
  const _FunetMoreSheet({required this.target});

  final FunetContentTarget target;

  @override
  State<_FunetMoreSheet> createState() => _FunetMoreSheetState();
}

class _FunetMoreSheetState extends State<_FunetMoreSheet> {
  bool _favoriteVisual = false;

  static const _favoriteYellow = Color(0xFFFFD54F);

  @override
  Widget build(BuildContext context) {
    final target = widget.target;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const FunetSheetHeader(
          title: 'Options',
          subtitle: 'Plus d\'actions',
        ),
        ListTile(
          leading: FunetIcon(
            FunetSymbols.star,
            filled: _favoriteVisual,
            color:
                _favoriteVisual ? _favoriteYellow : FunetColorRoles.neutralIcon,
          ),
          title: const Text('Favorite'),
          subtitle: Text(
            target.isDiscovert
                ? 'Enregistrer dans Discovert favoris'
                : 'Changer la couleur de l\'icône',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.5),
            ),
          ),
          onTap: () {
            if (target.isDiscovert) {
              DiscovertFavoritesStore.toggleFromIds(
                id: target.id,
                title: target.title,
                caption: target.subtitle ?? '',
                mediaUrl: target.mediaUrl ?? '',
                authorName: target.subtitle ?? '',
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    DiscovertFavoritesStore.isSaved(target.id)
                        ? 'Discovert enregistré dans Favoris'
                        : 'Retiré des favoris',
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            } else {
              setState(() => _favoriteVisual = !_favoriteVisual);
            }
          },
        ),
        if (target.supportsDownload)
          ListTile(
            leading: FunetIcon(
              FunetSymbols.download,
              color: FunetColorRoles.neutralIcon,
            ),
            title: const Text('Download'),
            onTap: () {
              Navigator.pop(context);
              FunetInteractions.downloadContent(context, target);
            },
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}
