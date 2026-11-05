import 'package:flutter/material.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_controllable_video.dart';

/// Mode immersif vertical optionnel pour une tendance vidéo.
class TendanceImmersivePage extends StatefulWidget {
  const TendanceImmersivePage({
    super.key,
    required this.topic,
    required this.videos,
  });

  final TendanceTopic topic;
  final List<TendancePublication> videos;

  static void open(
    BuildContext context, {
    required TendanceTopic topic,
    required List<TendancePublication> videos,
  }) {
    openFunetFullscreen(
      context,
      TendanceImmersivePage(topic: topic, videos: videos),
    );
  }

  @override
  State<TendanceImmersivePage> createState() => _TendanceImmersivePageState();
}

class _TendanceImmersivePageState extends State<TendanceImmersivePage> {
  late final PageController _controller;
  var _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.videos.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => FunetBackNavigation.pop(context),
                  icon: const FunetIcon(
                    FunetSymbols.close,
                    color: Colors.white,
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'Aucune vidéo pour cette tendance',
                    style: TextStyle(color: FunetColorRoles.secondaryText),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onVerticalDragEnd: (details) {
          if ((details.primaryVelocity ?? 0) > 400) {
            FunetBackNavigation.pop(context);
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _controller,
              scrollDirection: Axis.vertical,
              itemCount: widget.videos.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                final v = widget.videos[i];
                final duration = funetParseDurationLabel(v.durationLabel) ??
                    funetSeededDuration(v.id);
                return FunetControllableVideo(
                  videoId: 'immersive-${v.id}',
                  showDuration: true,
                  duration: duration,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (v.mediaUrl != null)
                        Image.network(v.mediaUrl!, fit: BoxFit.cover)
                      else
                        const ColoredBox(color: Colors.black),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.45),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.7),
                            ],
                          ),
                        ),
                      ),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 8, 14, 72),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () =>
                                        FunetBackNavigation.pop(context),
                                    icon: const FunetIcon(
                                      FunetSymbols.close,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      widget.topic.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Text(
                                'Glisse vers le bas pour quitter',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.white54,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '@${v.authorUsername}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                v.caption,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                v.engagementLabel,
                                style: TextStyle(
                                  color: FunetColorRoles.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            Positioned(
              right: 12,
              bottom: 120,
              child: Text(
                '${_index + 1}/${widget.videos.length}',
                style: TextStyle(color: FunetColorRoles.secondaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
