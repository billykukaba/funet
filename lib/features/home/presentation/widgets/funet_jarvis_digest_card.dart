import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/vision/funet_invisible_ai.dart';
import 'package:funet/core/vision/funet_jarvis_digest.dart';
import 'package:funet/core/voice/background_voice_service.dart';
import 'package:funet/core/widgets/funet_skeleton.dart';

/// Carte Digest JARVIS — affichage court + TTS si session active.
class FunetJarvisDigestCard extends StatefulWidget {
  const FunetJarvisDigestCard({
    super.key,
    this.provider = const LocalJarvisDigestProvider(),
    this.visibleSeconds = 5,
  });

  final JarvisDigestProvider provider;

  /// Durée d’affichage avant disparition fluide.
  final int visibleSeconds;

  @override
  State<FunetJarvisDigestCard> createState() => _FunetJarvisDigestCardState();
}

class _FunetJarvisDigestCardState extends State<FunetJarvisDigestCard>
    with SingleTickerProviderStateMixin {
  JarvisDigestSnapshot? _snapshot;
  var _loading = true;
  var _visible = true;
  late final AnimationController _dismiss;
  Timer? _autoHide;

  @override
  void initState() {
    super.initState();
    _dismiss = AnimationController(
      vsync: this,
      duration: FunetMotion.medium,
      value: 1,
    );
    _load();
  }

  @override
  void dispose() {
    _autoHide?.cancel();
    _dismiss.dispose();
    super.dispose();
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
    if (snap.enabled) {
      unawaited(_maybeSpeak(snap));
      _scheduleHide();
    }
  }

  Future<void> _maybeSpeak(JarvisDigestSnapshot snap) async {
    final jarvisOn = BackgroundVoiceService.instance.isSessionActive;
    if (!jarvisOn) return;
    final line = '${snap.greeting} ${snap.summaryLine}'.trim();
    if (line.isEmpty) return;
    try {
      await BackgroundVoiceService.instance.textToSpeech.speakAndWait(line);
    } catch (_) {
      // TTS optionnel — la carte reste affichée brièvement.
    }
    // Après la voix : relancer un court délai avant disparition.
    if (mounted && _visible) _scheduleHide();
  }

  void _scheduleHide() {
    _autoHide?.cancel();
    _autoHide = Timer(Duration(seconds: widget.visibleSeconds), () {
      if (!mounted || !_visible) return;
      _dismiss.reverse().whenComplete(() {
        if (mounted) setState(() => _visible = false);
      });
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
    if (snap == null || !snap.enabled || !_visible) {
      return const SizedBox.shrink();
    }

    return SizeTransition(
      sizeFactor: CurvedAnimation(
        parent: _dismiss,
        curve: FunetMotion.standardCurve,
      ),
      axisAlignment: -1,
      child: FadeTransition(
        opacity: _dismiss,
        child: Padding(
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
        ),
      ),
    );
  }
}
