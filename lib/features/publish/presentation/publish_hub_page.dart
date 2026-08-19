import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/features/publish/models/publish_type.dart';
import 'package:funet/features/publish/presentation/photo_video_editor_page.dart';
import 'package:funet/features/publish/presentation/publish_create_page.dart';

class PublishHubPage {
  const PublishHubPage._();

  static void open(BuildContext context) {
    openFunetFullscreen(context, const _PublishHubPage());
  }
}

class _PublishHubPage extends StatelessWidget {
  const _PublishHubPage();

  @override
  Widget build(BuildContext context) {
    return FunetFullscreenScaffold(
      title: 'Publier',
      subtitle: 'Choisissez un format FUNET',
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.05,
        ),
        itemCount: PublishType.values.length,
        itemBuilder: (_, i) {
          final type = PublishType.values[i];
          return Material(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              onTap: () {
                if (type == PublishType.videoFromPhotos) {
                  PhotoVideoEditorPage.open(context);
                  return;
                }
                PublishCreatePage.open(context, type);
              },
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(type.icon,
                        color: FunetColorRoles.neutralIcon, size: 28),
                    const Spacer(),
                    Text(
                      type.label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      type.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withOpacity(0.55),
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
