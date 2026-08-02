import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/vision/funet_invisible_ai.dart';
import 'package:funet/core/vision/funet_jarvis_digest.dart';
import 'package:funet/core/widgets/funet_skeleton.dart';

/// Carte Digest JARVIS en tête de fil Home — architecture + aperçu local.
class FunetJarvisDigestCard extends StatefulWidget {
  const FunetJarvisDigestCard({
    super.key,
    this.provider = const LocalJarvisDigestProvider(),
  });

  final JarvisDigestProvider provider;

  @override
  State<FunetJarvisDigestCard> createState() => _FunetJarvisDigestCardState();
}

class _FunetJarvisDigestCardState extends State<FunetJarvisDigestCard> {
  JarvisDigestSnapshot? _snapshot;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!FunetInvisibleAiPolicy.mayIntervene(
      'home_digest',
      hasUserValue: true,
    )) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final snap = await widget.provider.fetchDigest();
    if (!mounted) return;
    setState(() {
      _snapshot = snap;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(4, 4, 4, 12),
        child: FunetPublicationSkeleton(),
      );
    }

    final snap = _snapshot;
    if (snap == null || !snap.enabled) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: FunetSurfaces.pearlFill,
          borderRadius: FunetRadius.cardBorder,
          border: Border.all(color: FunetSurfaces.pearlBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  FunetIcon(
                    FunetSymbols.autoAwesome,
                    size: 18,
                    color: FunetColorRoles.brandAccent,
                    filled: true,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'JARVIS',
                      style: FunetTypography.labelMedium(
                        color: FunetColorRoles.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(snap.greeting, style: FunetTypography.titleSmall()),
              const SizedBox(height: 4),
              Text(
                snap.summaryLine,
                style: FunetTypography.bodySmall(
                  color: FunetColorRoles.secondaryText,
                ),
              ),
              if (snap.items.isNotEmpty) ...[
                const SizedBox(height: 10),
                for (final item in snap.items.take(3))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('·  ', style: TextStyle(height: 1.3)),
                        Expanded(
                          child: Text(
                            item.title,
                            style: FunetTypography.labelMedium(),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
