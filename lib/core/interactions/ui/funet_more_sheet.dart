import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  static const _danger = Color(0xFFFF6B6B);

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0C2E38),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.target;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const FunetSheetHeader(
          title: 'Options',
          subtitle: 'Actions sur cette publication',
        ),
        ListTile(
          leading: FunetIcon(
            FunetSymbols.star,
            filled: _favoriteVisual,
            color:
                _favoriteVisual ? _favoriteYellow : FunetColorRoles.neutralIcon,
          ),
          title: Text(target.isDiscovert ? 'Favoris Discovert' : 'Favori'),
          subtitle: Text(
            target.isDiscovert
                ? 'Enregistrer dans Discovert favoris'
                : 'Marquer comme favori',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.5),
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
              _snack(
                DiscovertFavoritesStore.isSaved(target.id)
                    ? 'Discovert enregistré dans Favoris'
                    : 'Retiré des favoris',
              );
            } else {
              setState(() => _favoriteVisual = !_favoriteVisual);
              _snack(
                _favoriteVisual ? 'Ajouté aux favoris' : 'Retiré des favoris',
              );
            }
          },
        ),
        ListTile(
          leading: FunetIcon(
            FunetSymbols.share,
            color: FunetColorRoles.neutralIcon,
          ),
          title: const Text('Partager'),
          onTap: () {
            Navigator.pop(context);
            FunetInteractions.openShare(context, target);
          },
        ),
        ListTile(
          leading: FunetIcon(
            FunetSymbols.link,
            color: FunetColorRoles.neutralIcon,
          ),
          title: const Text('Copier le lien'),
          onTap: () async {
            final link = 'https://funet.app/p/${target.id}';
            await Clipboard.setData(ClipboardData(text: link));
            if (!context.mounted) return;
            Navigator.pop(context);
            _snack('Lien copié');
          },
        ),
        if (target.supportsDownload)
          ListTile(
            leading: FunetIcon(
              FunetSymbols.download,
              color: FunetColorRoles.neutralIcon,
            ),
            title: const Text('Télécharger'),
            onTap: () {
              Navigator.pop(context);
              FunetInteractions.downloadContent(context, target);
            },
          ),
        ListTile(
          leading: FunetIcon(
            FunetSymbols.visibilityOff,
            color: FunetColorRoles.neutralIcon,
          ),
          title: const Text('Masquer'),
          subtitle: Text(
            'Ne plus afficher cette publication',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ),
          onTap: () {
            Navigator.pop(context);
            _snack('Publication masquée');
          },
        ),
        ListTile(
          leading: const Icon(
            Icons.flag_outlined,
            color: _danger,
          ),
          title: const Text(
            'Signaler',
            style: TextStyle(color: _danger),
          ),
          onTap: () {
            Navigator.pop(context);
            _snack('Signalement envoyé');
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
