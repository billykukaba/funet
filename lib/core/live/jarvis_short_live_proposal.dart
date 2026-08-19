import 'package:flutter/material.dart';
import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/widgets/funet_pressable.dart';

/// Proposition JARVIS HITL — découper un Live en Short Lives (jamais auto).
Future<void> showJarvisShortLiveProposal(
  BuildContext context, {
  required Publication publishedLive,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF141820),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'JARVIS',
                style: TextStyle(
                  color: FunetColorRoles.activeIndicator,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Ton Live est terminé et publié. J’ai détecté plusieurs moments intéressants. Veux-tu que je les transforme en Short Lives pour Flow ?',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 15,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 18),
              FunetPressable(
                onTap: () {
                  Navigator.pop(ctx);
                  FlowMockData.addShortLivesFromEndedLive(
                    sourceLiveId:
                        publishedLive.sourceLiveId ?? publishedLive.id,
                    sourceTitle: publishedLive.caption,
                    mediaUrl: publishedLive.mediaUrl,
                    author: publishedLive.authorName,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Short Lives créés — disponibles dans Flow · Pour toi',
                        ),
                      ),
                    );
                    FunetRootNavigation.goFlow();
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: FunetColorRoles.activeIndicator.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'Oui, créer des Short Lives',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              FunetPressable(
                onTap: () => Navigator.pop(ctx),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Pas maintenant',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.55),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
