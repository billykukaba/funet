import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';

class AuthPreviewCarousel extends StatefulWidget {
  const AuthPreviewCarousel({super.key});

  @override
  State<AuthPreviewCarousel> createState() => _AuthPreviewCarouselState();
}

class _AuthPreviewCarouselState extends State<AuthPreviewCarousel> {
  final _controller = PageController();
  int _index = 0;

  static const _slides = [
    _PreviewSlide(
      image: 'https://picsum.photos/id/64/800/500',
      title: 'Chat immersif',
      subtitle: 'Discussions en temps réel',
      icon: FunetSymbols.chatBubble,
    ),
    _PreviewSlide(
      image: 'https://picsum.photos/id/65/800/500',
      title: 'Lives FUNET',
      subtitle: 'Streams & communauté',
      icon: FunetSymbols.sensors,
    ),
    _PreviewSlide(
      image: 'https://picsum.photos/id/66/800/500',
      title: 'Flow infini',
      subtitle: 'Short videos sans fin',
      icon: FunetSymbols.playCircle,
    ),
    _PreviewSlide(
      image: 'https://picsum.photos/id/67/800/500',
      title: 'Fusion · 5 personnes',
      subtitle: 'Appels vocaux & vidéo',
      icon: FunetSymbols.fusion,
    ),
    _PreviewSlide(
      image: 'https://picsum.photos/id/68/800/500',
      title: 'Publications photo',
      subtitle: 'Feed premium futuriste',
      icon: FunetSymbols.photo,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 140,
          child: PageView.builder(
            controller: _controller,
            onPageChanged: (i) => setState(() => _index = i),
            itemCount: _slides.length,
            itemBuilder: (_, i) {
              final slide = _slides[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        slide.image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                FunetColorRoles.neutralSurfaceStrong,
                                Colors.black.withOpacity(0.85),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Center(
                            child: FunetIcon(
                              slide.icon,
                              size: 40,
                              color: FunetColorRoles.neutralIcon,
                            ),
                          ),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.2),
                              Colors.black.withOpacity(0.75),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            FunetIcon(slide.icon,
                                color: FunetColorRoles.neutralIcon, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    slide.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    slide.subtitle,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.white.withOpacity(0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _slides.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == _index ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: i == _index
                    ? FunetColorRoles.activeIndicator
                    : Colors.white.withOpacity(0.25),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PreviewSlide {
  const _PreviewSlide({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String image;
  final String title;
  final String subtitle;
  final IconData icon;
}
