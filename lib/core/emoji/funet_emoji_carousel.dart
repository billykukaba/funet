import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:funet/core/emoji/funet_emoji_model.dart';
import 'package:funet/core/emoji/funet_living_emoji.dart';
import 'package:funet/core/emoji/funet_living_emoji_catalog.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Carrousel d’émojis premium vivants (style galerie).
class FunetEmojiCarousel extends StatefulWidget {
  const FunetEmojiCarousel({
    super.key,
    this.emojis,
    this.height = 220,
    this.onSelect,
    this.initialIndex = 0,
  });

  final List<FunetEmojiModel>? emojis;
  final double height;
  final ValueChanged<FunetEmojiModel>? onSelect;
  final int initialIndex;

  @override
  State<FunetEmojiCarousel> createState() => _FunetEmojiCarouselState();
}

class _FunetEmojiCarouselState extends State<FunetEmojiCarousel> {
  late int _index;

  List<FunetEmojiModel> get _items =>
      widget.emojis ?? FunetLivingEmojiCatalog.all;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, (_items.length - 1).clamp(0, 9999));
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    if (items.isEmpty) return const SizedBox.shrink();

    const accent = FunetColorRoles.activeIndicator;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CarouselSlider.builder(
          itemCount: items.length,
          options: CarouselOptions(
            height: widget.height,
            enlargeCenterPage: true,
            enableInfiniteScroll: items.length > 2,
            viewportFraction: 0.55,
            onPageChanged: (i, _) => setState(() => _index = i),
          ),
          itemBuilder: (context, index, _) {
            final emoji = items[index];
            final active = index == _index;
            return _EmojiCard(
              emoji: emoji,
              isActive: active,
              accent: accent,
              onTap: () => widget.onSelect?.call(emoji),
            );
          },
        ),
        const SizedBox(height: 10),
        Text(
          items[_index].name.toUpperCase(),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
            color: accent,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${_index + 1} / ${items.length}',
          style: TextStyle(
            fontSize: 11,
            color: FunetColorRoles.secondaryText.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}

class _EmojiCard extends StatelessWidget {
  const _EmojiCard({
    required this.emoji,
    required this.isActive,
    required this.accent,
    this.onTap,
  });

  final FunetEmojiModel emoji;
  final bool isActive;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final duration = FunetMotion.duration(context, FunetMotion.fast);
    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(24),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: accent.withOpacity(0.28),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
        border: Border.all(
          color: isActive ? accent.withOpacity(0.55) : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    isActive ? accent.withOpacity(0.14) : Colors.transparent,
                    const Color(0xFF1E1E1E),
                  ],
                  radius: 0.85,
                ),
              ),
            ),
            Center(
              child: FunetLivingEmoji(
                emoji: emoji,
                size: isActive ? 96 : 72,
                isActive: isActive,
                onTap: onTap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
