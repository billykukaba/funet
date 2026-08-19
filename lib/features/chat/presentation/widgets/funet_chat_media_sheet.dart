import 'package:flutter/material.dart';
import 'package:funet/core/messaging/funet_chat_media.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_semantic_icon_colors.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';

/// Menu média élégant (caméra / galerie) pour la barre de saisie chat.
Future<FunetChatMediaSource?> showFunetChatMediaSheet(BuildContext context) {
  return showFunetSheet<FunetChatMediaSource>(
    context,
    child: const _FunetChatMediaSheet(),
  );
}

class _FunetChatMediaSheet extends StatelessWidget {
  const _FunetChatMediaSheet();

  static const _options = <_MediaOption>[
    _MediaOption(
      source: FunetChatMediaSource.takePhoto,
      icon: FunetSymbols.cameraAlt,
      color: FunetSemanticIconColors.camera,
      title: 'Prendre une photo',
      subtitle: 'Ouvrir la caméra',
    ),
    _MediaOption(
      source: FunetChatMediaSource.recordVideo,
      icon: FunetSymbols.videocam,
      color: FunetSemanticIconColors.callVideo,
      title: 'Enregistrer une vidéo',
      subtitle: 'Filmer un moment',
    ),
    _MediaOption(
      source: FunetChatMediaSource.galleryPhoto,
      icon: FunetSymbols.photo,
      color: FunetSemanticIconColors.gallery,
      title: 'Choisir une photo dans la galerie',
      subtitle: 'Images déjà enregistrées',
    ),
    _MediaOption(
      source: FunetChatMediaSource.galleryVideo,
      icon: FunetSymbols.playCircle,
      color: FunetSemanticIconColors.explore,
      title: 'Choisir une vidéo dans la galerie',
      subtitle: 'Vidéos déjà enregistrées',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const FunetSheetHeader(
          title: 'Médias',
          subtitle: 'Photo ou vidéo pour ce message',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
          child: Column(
            children: [
              for (final option in _options) ...[
                _MediaTile(option: option),
                if (option != _options.last) const SizedBox(height: 6),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MediaOption {
  const _MediaOption({
    required this.source,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final FunetChatMediaSource source;
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({required this.option});

  final _MediaOption option;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.pop(context, option.source),
        borderRadius: BorderRadius.circular(FunetRadius.m),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: option.color.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(FunetRadius.m),
                  border: Border.all(
                    color: option.color.withOpacity(0.35),
                  ),
                ),
                alignment: Alignment.center,
                child: FunetIcon(
                  option.icon,
                  size: 22,
                  color: option.color,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      option.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: FunetColorRoles.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              FunetIcon(
                FunetSymbols.chevronRight,
                size: 20,
                color: FunetColorRoles.neutralIcon.withOpacity(0.55),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
