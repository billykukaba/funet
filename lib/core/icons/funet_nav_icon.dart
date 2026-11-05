import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_icon_painter_base.dart';
import 'package:funet/core/icons/funet_icon_state.dart';
import 'package:funet/core/icons/funet_icon_tokens.dart';
import 'package:funet/core/icons/glyphs/funet_discover_glyph_painter.dart';
import 'package:funet/core/icons/glyphs/funet_flow_glyph_painter.dart';
import 'package:funet/core/icons/glyphs/funet_fusion_glyph_painter.dart';
import 'package:funet/core/icons/glyphs/funet_home_glyph_painter.dart';
import 'package:funet/core/widgets/funet_chat_icon.dart';

/// Les 5 glyphes de navigation principale (Moi exclu — avatar).
enum FunetNavIconKind {
  home,
  flow,
  discover,
  chat,
  fusion,
}

/// API unique — famille FUNET Icon System.
///
/// Actif : FUNET Blue + fill (selon glyph) + micro-glow subtil.
/// Inactif : outline neutre. Même géométrie.
/// Chat : glyphe dédié [FunetChatIcon] (bulle + queue + 3 points).
class FunetNavIcon extends StatelessWidget {
  const FunetNavIcon({
    super.key,
    required this.kind,
    this.active = false,
    this.size = FunetIconTokens.navIconBox,
    this.color,
    this.semanticLabel,
  });

  final FunetNavIconKind kind;
  final bool active;
  final double size;
  final Color? color;
  final String? semanticLabel;

  FunetIconState get _state =>
      active ? FunetIconState.active : FunetIconState.inactive;

  FunetIconPainterBase _basePainter() {
    final state = _state;
    return switch (kind) {
      FunetNavIconKind.home => FunetHomeGlyphPainter(
          state: state,
          colorOverride: color,
        ),
      FunetNavIconKind.flow => FunetFlowGlyphPainter(
          state: state,
          colorOverride: color,
        ),
      FunetNavIconKind.discover => FunetDiscoverGlyphPainter(
          state: state,
          colorOverride: color,
        ),
      FunetNavIconKind.fusion => FunetFusionGlyphPainter(
          state: state,
          colorOverride: color,
        ),
      FunetNavIconKind.chat =>
        throw StateError('Chat utilise FunetChatIcon, pas FunetIconPainterBase.'),
    };
  }

  Widget _buildGlyph() {
    if (kind == FunetNavIconKind.chat) {
      return FunetChatIcon(
        size: size,
        active: active,
        activeColor: color ?? FunetIconTokens.iconActiveColor,
        inactiveColor: color ?? FunetIconTokens.iconInactiveColor,
        semanticLabel: semanticLabel ?? defaultLabel(kind),
      );
    }
    return CustomPaint(
      size: Size.square(size),
      painter: _basePainter(),
    );
  }

  static String defaultLabel(FunetNavIconKind kind) => switch (kind) {
        FunetNavIconKind.home => 'Accueil',
        FunetNavIconKind.flow => 'Flow',
        FunetNavIconKind.discover => 'Découvrir',
        FunetNavIconKind.chat => 'Messages',
        FunetNavIconKind.fusion => 'Fusion',
      };

  @override
  Widget build(BuildContext context) {
    // Taille identique actif / inactif — aucun scale.
    final glyph = _buildGlyph();

    return Semantics(
      label: semanticLabel ?? defaultLabel(kind),
      selected: active,
      child: SizedBox(
        width: size,
        height: size,
        child: active
            ? DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: FunetIconTokens.iconActiveColor.withValues(
                        alpha: FunetIconTokens.iconActiveGlowOpacity,
                      ),
                      blurRadius: FunetIconTokens.iconActiveGlowBlur,
                      spreadRadius: FunetIconTokens.iconActiveGlowSpread,
                    ),
                  ],
                ),
                child: glyph,
              )
            : glyph,
      ),
    );
  }
}
