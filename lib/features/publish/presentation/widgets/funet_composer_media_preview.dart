import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/features/publish/models/composer_draft.dart';

/// Aperçu des médias sélectionnés dans le compositeur.
class FunetComposerMediaPreview extends StatelessWidget {
  const FunetComposerMediaPreview({
    super.key,
    required this.attachments,
    required this.onRemove,
    this.onReplace,
  });

  final List<ComposerAttachment> attachments;
  final ValueChanged<String> onRemove;
  final ValueChanged<String>? onReplace;

  @override
  Widget build(BuildContext context) {
    if (attachments.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final a in attachments) _tile(context, a),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, ComposerAttachment a) {
    final w = MediaQuery.sizeOf(context).width;
    final tileW = w < 400 ? (w - 80) / 2 : 140.0;

    return SizedBox(
      width: tileW.clamp(110, 160),
      child: AspectRatio(
        aspectRatio: a.kind == ComposerAttachmentKind.audio ? 2.4 : 1,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(FunetRadius.image),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: FunetColorRoles.neutralSurfaceStrong,
                child: a.kind == ComposerAttachmentKind.photo && a.bytes != null
                    ? Image.memory(a.bytes!, fit: BoxFit.cover)
                    : _placeholder(a),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: _circleBtn(
                  icon: FunetSymbols.close,
                  onTap: () => onRemove(a.id),
                  semanticLabel: 'Supprimer le média',
                ),
              ),
              if (onReplace != null && a.kind != ComposerAttachmentKind.audio)
                Positioned(
                  bottom: 4,
                  left: 4,
                  child: _circleBtn(
                    icon: FunetSymbols.photo,
                    onTap: () => onReplace!(a.id),
                    semanticLabel: 'Remplacer le média',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder(ComposerAttachment a) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FunetIcon(
            switch (a.kind) {
              ComposerAttachmentKind.photo => FunetSymbols.photo,
              ComposerAttachmentKind.video => FunetSymbols.videocam,
              ComposerAttachmentKind.audio => FunetSymbols.graphicEq,
            },
            size: 28,
            color: FunetColorRoles.neutralIcon,
          ),
          if (a.durationLabel != null) ...[
            const SizedBox(height: 4),
            Text(
              a.durationLabel!,
              style: const TextStyle(
                fontSize: 11,
                color: FunetColorRoles.secondaryText,
              ),
            ),
          ] else if (a.name != null) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                a.name!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: FunetColorRoles.secondaryText,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _circleBtn({
    required IconData icon,
    required VoidCallback onTap,
    required String semanticLabel,
  }) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.black.withOpacity(0.55),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child:
                FunetIcon(icon, size: 14, color: FunetColorRoles.textPrimary),
          ),
        ),
      ),
    );
  }
}
