import 'dart:math' as math;

import 'package:flutter/material.dart';

/// ============================================================
/// FUNET — CONVERSATION PATTERN ENGINE
/// ============================================================
///
/// Moteur de motifs décoratifs pour les conversations FUNET.
///
/// OBJECTIF :
///
/// - fond extrêmement riche
/// - beaucoup de petits motifs
/// - motifs originaux FUNET
/// - rendu très discret
/// - aucune image externe
/// - aucun asset
/// - rendu Canvas / CustomPainter
/// - composition déterministe
///
/// Le moteur génère une composition stable à partir d'un seed.
/// ============================================================

enum FunetPatternKind {
  heart,
  star,
  sparkle,
  chat,
  doubleChat,
  phone,
  camera,
  video,
  microphone,
  headphones,
  play,
  music,
  share,
  download,
  globe,
  moon,
  sun,
  cloud,
  flower,
  leaf,
  planet,
  ring,
  smile,
  eye,
  neural,
  circuit,
  node,
  flow,
  fusion,
  discover,
  user,
  group,
  lock,
  bolt,
  diamond,
  wave,
  infinity,
  plus,
  dots,
}

enum FunetPatternCategory {
  communication,
  social,
  media,
  creation,
  funet,
  omni,
  world,
  abstract,
}

class FunetPatternDefinition {
  final FunetPatternKind kind;
  final FunetPatternCategory category;

  const FunetPatternDefinition({
    required this.kind,
    required this.category,
  });
}

/// ============================================================
/// BIBLIOTHÈQUE DE MOTIFS
/// ============================================================

class FunetPatternLibrary {
  static const List<FunetPatternDefinition> all = [
    // Communication
    FunetPatternDefinition(
      kind: FunetPatternKind.chat,
      category: FunetPatternCategory.communication,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.doubleChat,
      category: FunetPatternCategory.communication,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.phone,
      category: FunetPatternCategory.communication,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.microphone,
      category: FunetPatternCategory.communication,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.headphones,
      category: FunetPatternCategory.communication,
    ),

    // Social
    FunetPatternDefinition(
      kind: FunetPatternKind.heart,
      category: FunetPatternCategory.social,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.star,
      category: FunetPatternCategory.social,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.smile,
      category: FunetPatternCategory.social,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.user,
      category: FunetPatternCategory.social,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.group,
      category: FunetPatternCategory.social,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.share,
      category: FunetPatternCategory.social,
    ),

    // Média
    FunetPatternDefinition(
      kind: FunetPatternKind.camera,
      category: FunetPatternCategory.media,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.video,
      category: FunetPatternCategory.media,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.play,
      category: FunetPatternCategory.media,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.music,
      category: FunetPatternCategory.media,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.download,
      category: FunetPatternCategory.media,
    ),

    // Création
    FunetPatternDefinition(
      kind: FunetPatternKind.flower,
      category: FunetPatternCategory.creation,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.leaf,
      category: FunetPatternCategory.creation,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.wave,
      category: FunetPatternCategory.creation,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.diamond,
      category: FunetPatternCategory.creation,
    ),

    // FUNET
    FunetPatternDefinition(
      kind: FunetPatternKind.flow,
      category: FunetPatternCategory.funet,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.fusion,
      category: FunetPatternCategory.funet,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.discover,
      category: FunetPatternCategory.funet,
    ),

    // OMNI / IA
    FunetPatternDefinition(
      kind: FunetPatternKind.eye,
      category: FunetPatternCategory.omni,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.neural,
      category: FunetPatternCategory.omni,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.circuit,
      category: FunetPatternCategory.omni,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.node,
      category: FunetPatternCategory.omni,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.infinity,
      category: FunetPatternCategory.omni,
    ),

    // Monde
    FunetPatternDefinition(
      kind: FunetPatternKind.globe,
      category: FunetPatternCategory.world,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.moon,
      category: FunetPatternCategory.world,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.sun,
      category: FunetPatternCategory.world,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.cloud,
      category: FunetPatternCategory.world,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.planet,
      category: FunetPatternCategory.world,
    ),

    // Abstrait
    FunetPatternDefinition(
      kind: FunetPatternKind.sparkle,
      category: FunetPatternCategory.abstract,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.ring,
      category: FunetPatternCategory.abstract,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.bolt,
      category: FunetPatternCategory.abstract,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.plus,
      category: FunetPatternCategory.abstract,
    ),
    FunetPatternDefinition(
      kind: FunetPatternKind.dots,
      category: FunetPatternCategory.abstract,
    ),
  ];
}

/// ============================================================
/// CONFIGURATION DU THÈME
/// ============================================================

class FunetConversationPatternConfig {
  final int seed;

  final Color baseColor;
  final Color accentColor;

  final double density;

  final double minimumOpacity;
  final double maximumOpacity;

  final double minimumSize;
  final double maximumSize;

  const FunetConversationPatternConfig({
    required this.seed,
    required this.baseColor,
    required this.accentColor,
    this.density = 1.0,
    this.minimumOpacity = 0.025,
    this.maximumOpacity = 0.075,
    this.minimumSize = 12,
    this.maximumSize = 42,
  });
}

/// ============================================================
/// CONFIGURATIONS DES 5 THÈMES
/// ============================================================

class FunetConversationPatternThemes {
  static const funetBlue = FunetConversationPatternConfig(
    seed: 74291,
    baseColor: Color(0xFFE8F2FF),
    accentColor: Color(0xFF168CFF),
    density: 1.0,
  );

  static const rose = FunetConversationPatternConfig(
    seed: 19384,
    baseColor: Color(0xFFFFEAF2),
    accentColor: Color(0xFFFF5C9A),
    density: 1.0,
  );

  static const black = FunetConversationPatternConfig(
    seed: 52918,
    baseColor: Color(0xFFF0F0F0),
    accentColor: Color(0xFFBDBDBD),
    density: 0.95,
  );

  static const gray = FunetConversationPatternConfig(
    seed: 31672,
    baseColor: Color(0xFFE6E6E6),
    accentColor: Color(0xFF9C9C9C),
    density: 1.0,
  );

  static const white = FunetConversationPatternConfig(
    seed: 86421,
    baseColor: Color(0xFF303030),
    accentColor: Color(0xFF168CFF),
    density: 0.92,
    minimumOpacity: 0.018,
    maximumOpacity: 0.055,
  );
}

/// ============================================================
/// INSTANCE DE MOTIF
/// ============================================================

class _FunetPatternInstance {
  final FunetPatternKind kind;
  final Offset position;
  final double size;
  final double rotation;
  final double opacity;
  final bool accent;

  const _FunetPatternInstance({
    required this.kind,
    required this.position,
    required this.size,
    required this.rotation,
    required this.opacity,
    required this.accent,
  });
}

/// ============================================================
/// WIDGET PRINCIPAL
/// ============================================================

class FunetConversationPatternBackground extends StatelessWidget {
  final FunetConversationPatternConfig config;

  final Widget child;

  const FunetConversationPatternBackground({
    super.key,
    required this.config,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: FunetConversationPatternPainter(
        config: config,
      ),
      child: child,
    );
  }
}

/// ============================================================
/// PAINTER
/// ============================================================

class FunetConversationPatternPainter extends CustomPainter {
  final FunetConversationPatternConfig config;

  FunetConversationPatternPainter({
    required this.config,
  });

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    if (size.isEmpty) {
      return;
    }

    final random = math.Random(config.seed);

    final patterns = _generatePatterns(
      size,
      random,
    );

    for (final pattern in patterns) {
      _paintPattern(
        canvas,
        pattern,
      );
    }
  }

  List<_FunetPatternInstance> _generatePatterns(
    Size size,
    math.Random random,
  ) {
    final result = <_FunetPatternInstance>[];

    final area = size.width * size.height;

    /// Densité volontairement élevée.
    ///
    /// Sur une surface de téléphone classique,
    /// cela donne beaucoup de petits éléments,
    /// mais avec une opacité extrêmement faible.
    final count = math.max(
      90,
      (area / 6200 * config.density).round(),
    );

    for (var i = 0; i < count; i++) {
      final definition = FunetPatternLibrary.all[random.nextInt(
        FunetPatternLibrary.all.length,
      )];

      final x = random.nextDouble() * size.width;

      final y = random.nextDouble() * size.height;

      final sizeRange = config.maximumSize - config.minimumSize;

      final motifSize = config.minimumSize + random.nextDouble() * sizeRange;

      final rotation = (random.nextDouble() - 0.5) * math.pi * 0.55;

      final opacity = config.minimumOpacity +
          random.nextDouble() * (config.maximumOpacity - config.minimumOpacity);

      /// Environ 10 % de motifs légèrement
      /// plus visibles.
      final accent = random.nextDouble() < 0.10;

      result.add(
        _FunetPatternInstance(
          kind: definition.kind,
          position: Offset(x, y),
          size: motifSize,
          rotation: rotation,
          opacity: opacity,
          accent: accent,
        ),
      );
    }

    return result;
  }

  void _paintPattern(
    Canvas canvas,
    _FunetPatternInstance pattern,
  ) {
    final color = pattern.accent ? config.accentColor : config.baseColor;

    final paint = Paint()
      ..color = color.withValues(
        alpha: pattern.opacity,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(
        0.9,
        pattern.size * 0.055,
      )
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.save();

    canvas.translate(
      pattern.position.dx,
      pattern.position.dy,
    );

    canvas.rotate(
      pattern.rotation,
    );

    final half = pattern.size / 2;

    switch (pattern.kind) {
      case FunetPatternKind.heart:
        _heart(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.star:
        _star(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.sparkle:
        _sparkle(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.chat:
        _chat(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.doubleChat:
        _doubleChat(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.phone:
        _phone(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.camera:
        _camera(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.video:
        _video(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.microphone:
        _microphone(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.headphones:
        _headphones(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.play:
        _play(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.music:
        _music(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.share:
        _share(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.download:
        _download(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.globe:
        _globe(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.moon:
        _moon(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.sun:
        _sun(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.cloud:
        _cloud(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.flower:
        _flower(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.leaf:
        _leaf(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.planet:
        _planet(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.ring:
        canvas.drawCircle(
          Offset.zero,
          half * 0.62,
          paint,
        );
        break;

      case FunetPatternKind.smile:
        _smile(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.eye:
        _eye(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.neural:
        _neural(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.circuit:
        _circuit(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.node:
        _node(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.flow:
        _flow(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.fusion:
        _fusion(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.discover:
        _discover(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.user:
        _user(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.group:
        _group(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.lock:
        _lock(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.bolt:
        _bolt(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.diamond:
        _diamond(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.wave:
        _wave(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.infinity:
        _infinity(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.plus:
        _plus(
          canvas,
          paint,
          half,
        );
        break;

      case FunetPatternKind.dots:
        _dots(
          canvas,
          paint,
          half,
        );
        break;
    }

    canvas.restore();
  }

  // ==========================================================
  // MOTIFS
  // ==========================================================

  void _heart(
    Canvas c,
    Paint p,
    double s,
  ) {
    final path = Path()
      ..moveTo(0, s * 0.8)
      ..cubicTo(
        -s * 1.2,
        s * 0.05,
        -s * 0.55,
        -s * 0.75,
        0,
        -s * 0.25,
      )
      ..cubicTo(
        s * 0.55,
        -s * 0.75,
        s * 1.2,
        s * 0.05,
        0,
        s * 0.8,
      );

    c.drawPath(path, p);
  }

  void _star(
    Canvas c,
    Paint p,
    double s,
  ) {
    final path = Path();

    for (var i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + i * math.pi / 5;

      final radius = i.isEven ? s : s * 0.42;

      final point = Offset(
        math.cos(angle) * radius,
        math.sin(angle) * radius,
      );

      if (i == 0) {
        path.moveTo(
          point.dx,
          point.dy,
        );
      } else {
        path.lineTo(
          point.dx,
          point.dy,
        );
      }
    }

    path.close();

    c.drawPath(path, p);
  }

  void _sparkle(
    Canvas c,
    Paint p,
    double s,
  ) {
    c.drawLine(
      Offset(-s, 0),
      Offset(s, 0),
      p,
    );

    c.drawLine(
      Offset(0, -s),
      Offset(0, s),
      p,
    );

    c.drawLine(
      Offset(-s * .55, -s * .55),
      Offset(s * .55, s * .55),
      p,
    );

    c.drawLine(
      Offset(s * .55, -s * .55),
      Offset(-s * .55, s * .55),
      p,
    );
  }

  void _chat(
    Canvas c,
    Paint p,
    double s,
  ) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset.zero,
        width: s * 1.6,
        height: s * 1.15,
      ),
      Radius.circular(s * .22),
    );

    c.drawRRect(rect, p);

    final tail = Path()
      ..moveTo(
        -s * .2,
        s * .55,
      )
      ..lineTo(
        -s * .45,
        s * .95,
      )
      ..lineTo(
        s * .05,
        s * .58,
      );

    c.drawPath(tail, p);
  }

  void _doubleChat(
    Canvas c,
    Paint p,
    double s,
  ) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            s * .18,
            -s * .12,
          ),
          width: s * 1.35,
          height: s * .9,
        ),
        Radius.circular(s * .2),
      ),
      p,
    );

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            -s * .18,
            s * .18,
          ),
          width: s * 1.35,
          height: s * .9,
        ),
        Radius.circular(s * .2),
      ),
      p,
    );
  }

  void _phone(
    Canvas c,
    Paint p,
    double s,
  ) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: s * 1.05,
          height: s * 1.8,
        ),
        Radius.circular(s * .2),
      ),
      p,
    );

    c.drawCircle(
      Offset(0, s * .67),
      s * .08,
      p,
    );
  }

  void _camera(
    Canvas c,
    Paint p,
    double s,
  ) {
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset.zero,
        width: s * 1.75,
        height: s * 1.15,
      ),
      Radius.circular(s * .18),
    );

    c.drawRRect(body, p);

    c.drawCircle(
      Offset.zero,
      s * .34,
      p,
    );

    final top = Path()
      ..moveTo(-s * .5, -s * .58)
      ..lineTo(-s * .2, -s * .85)
      ..lineTo(s * .2, -s * .85)
      ..lineTo(s * .5, -s * .58);

    c.drawPath(top, p);
  }

  void _video(
    Canvas c,
    Paint p,
    double s,
  ) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: s * 1.55,
          height: s * 1.05,
        ),
        Radius.circular(s * .16),
      ),
      p,
    );

    final path = Path()
      ..moveTo(
        -s * .2,
        -s * .3,
      )
      ..lineTo(
        s * .42,
        0,
      )
      ..lineTo(
        -s * .2,
        s * .3,
      )
      ..close();

    c.drawPath(path, p);
  }

  void _microphone(
    Canvas c,
    Paint p,
    double s,
  ) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, -s * .15),
          width: s * .6,
          height: s * 1.2,
        ),
        Radius.circular(s * .3),
      ),
      p,
    );

    final arc = Rect.fromCenter(
      center: Offset(0, s * .15),
      width: s * 1.25,
      height: s * 1.05,
    );

    c.drawArc(
      arc,
      0,
      math.pi,
      false,
      p,
    );

    c.drawLine(
      Offset(0, s * .65),
      Offset(0, s * .95),
      p,
    );
  }

  void _headphones(
    Canvas c,
    Paint p,
    double s,
  ) {
    c.drawArc(
      Rect.fromCenter(
        center: Offset.zero,
        width: s * 1.6,
        height: s * 1.55,
      ),
      math.pi,
      math.pi,
      false,
      p,
    );

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            -s * .72,
            s * .2,
          ),
          width: s * .3,
          height: s * .7,
        ),
        Radius.circular(s * .12),
      ),
      p,
    );

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            s * .72,
            s * .2,
          ),
          width: s * .3,
          height: s * .7,
        ),
        Radius.circular(s * .12),
      ),
      p,
    );
  }

  void _play(
    Canvas c,
    Paint p,
    double s,
  ) {
    final path = Path()
      ..moveTo(
        -s * .35,
        -s * .55,
      )
      ..lineTo(
        s * .55,
        0,
      )
      ..lineTo(
        -s * .35,
        s * .55,
      )
      ..close();

    c.drawPath(path, p);
  }

  void _music(
    Canvas c,
    Paint p,
    double s,
  ) {
    c.drawLine(
      Offset(s * .2, -s * .65),
      Offset(s * .2, s * .35),
      p,
    );

    c.drawLine(
      Offset(s * .2, -s * .65),
      Offset(s * .7, -s * .78),
      p,
    );

    c.drawCircle(
      Offset(-s * .05, s * .48),
      s * .25,
      p,
    );
  }

  void _share(
    Canvas c,
    Paint p,
    double s,
  ) {
    final a = Offset(-s * .55, 0);
    final b = Offset(s * .35, -s * .5);
    final d = Offset(s * .35, s * .5);

    c.drawCircle(a, s * .18, p);
    c.drawCircle(b, s * .18, p);
    c.drawCircle(d, s * .18, p);

    c.drawLine(a, b, p);
    c.drawLine(a, d, p);
  }

  void _download(
    Canvas c,
    Paint p,
    double s,
  ) {
    c.drawLine(
      Offset(0, -s * .65),
      Offset(0, s * .2),
      p,
    );

    final arrow = Path()
      ..moveTo(
        -s * .35,
        -s * .02,
      )
      ..lineTo(
        0,
        s * .35,
      )
      ..lineTo(
        s * .35,
        -s * .02,
      );

    c.drawPath(arrow, p);

    c.drawLine(
      Offset(-s * .55, s * .55),
      Offset(s * .55, s * .55),
      p,
    );
  }

  void _globe(
    Canvas c,
    Paint p,
    double s,
  ) {
    c.drawCircle(
      Offset.zero,
      s * .72,
      p,
    );

    c.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: s * .55,
        height: s * 1.4,
      ),
      p,
    );

    c.drawLine(
      Offset(-s * .7, 0),
      Offset(s * .7, 0),
      p,
    );
  }

  void _moon(
    Canvas c,
    Paint p,
    double s,
  ) {
    final path = Path()
      ..moveTo(
        s * .45,
        -s * .7,
      )
      ..arcToPoint(
        Offset(
          s * .35,
          s * .7,
        ),
        radius: Radius.circular(s),
        clockwise: true,
      )
      ..arcToPoint(
        Offset(
          s * .45,
          -s * .7,
        ),
        radius: Radius.circular(s * .7),
        clockwise: false,
      );

    c.drawPath(path, p);
  }

  void _sun(
    Canvas c,
    Paint p,
    double s,
  ) {
    c.drawCircle(
      Offset.zero,
      s * .35,
      p,
    );

    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;

      final start = Offset(
        math.cos(angle) * s * .58,
        math.sin(angle) * s * .58,
      );

      final end = Offset(
        math.cos(angle) * s * .88,
        math.sin(angle) * s * .88,
      );

      c.drawLine(
        start,
        end,
        p,
      );
    }
  }

  void _cloud(
    Canvas c,
    Paint p,
    double s,
  ) {
    final path = Path()
      ..moveTo(
        -s * .7,
        s * .25,
      )
      ..cubicTo(
        -s * .8,
        -s * .1,
        -s * .5,
        -s * .45,
        -s * .15,
        -s * .35,
      )
      ..cubicTo(
        s * .05,
        -s * .75,
        s * .7,
        -s * .6,
        s * .55,
        -s * .1,
      )
      ..cubicTo(
        s * 1.0,
        -s * .05,
        s * .9,
        s * .4,
        s * .55,
        s * .4,
      )
      ..lineTo(
        -s * .7,
        s * .4,
      );

    c.drawPath(path, p);
  }

  void _flower(
    Canvas c,
    Paint p,
    double s,
  ) {
    for (var i = 0; i < 6; i++) {
      final angle = i * math.pi / 3;

      final center = Offset(
        math.cos(angle) * s * .38,
        math.sin(angle) * s * .38,
      );

      c.drawOval(
        Rect.fromCenter(
          center: center,
          width: s * .48,
          height: s * .8,
        ),
        p,
      );
    }

    c.drawCircle(
      Offset.zero,
      s * .15,
      p,
    );
  }

  void _leaf(
    Canvas c,
    Paint p,
    double s,
  ) {
    final path = Path()
      ..moveTo(0, s * .75)
      ..quadraticBezierTo(
        -s * .85,
        0,
        0,
        -s * .75,
      )
      ..quadraticBezierTo(
        s * .85,
        0,
        0,
        s * .75,
      );

    c.drawPath(path, p);

    c.drawLine(
      Offset(0, s * .65),
      Offset(0, -s * .55),
      p,
    );
  }

  void _planet(
    Canvas c,
    Paint p,
    double s,
  ) {
    c.drawCircle(
      Offset.zero,
      s * .52,
      p,
    );

    c.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: s * 1.9,
        height: s * .48,
      ),
      p,
    );
  }

  void _smile(
    Canvas c,
    Paint p,
    double s,
  ) {
    c.drawCircle(
      Offset.zero,
      s * .7,
      p,
    );

    c.drawCircle(
      Offset(-s * .23, -s * .18),
      s * .07,
      p,
    );

    c.drawCircle(
      Offset(s * .23, -s * .18),
      s * .07,
      p,
    );

    c.drawArc(
      Rect.fromCenter(
        center: Offset(0, s * .05),
        width: s * .8,
        height: s * .55,
      ),
      0.2,
      math.pi - 0.4,
      false,
      p,
    );
  }

  void _eye(
    Canvas c,
    Paint p,
    double s,
  ) {
    final path = Path()
      ..moveTo(
        -s,
        0,
      )
      ..quadraticBezierTo(
        0,
        -s * .72,
        s,
        0,
      )
      ..quadraticBezierTo(
        0,
        s * .72,
        -s,
        0,
      );

    c.drawPath(path, p);

    c.drawCircle(
      Offset.zero,
      s * .25,
      p,
    );
  }

  void _neural(
    Canvas c,
    Paint p,
    double s,
  ) {
    final points = [
      Offset(-s * .7, -s * .35),
      Offset(0, -s * .7),
      Offset(s * .65, -s * .2),
      Offset(-s * .4, s * .55),
      Offset(s * .55, s * .55),
    ];

    for (final point in points) {
      c.drawCircle(
        point,
        s * .11,
        p,
      );
    }

    c.drawLine(points[0], points[1], p);
    c.drawLine(points[1], points[2], p);
    c.drawLine(points[0], points[3], p);
    c.drawLine(points[3], points[4], p);
    c.drawLine(points[2], points[4], p);
  }

  void _circuit(
    Canvas c,
    Paint p,
    double s,
  ) {
    final path = Path()
      ..moveTo(-s, 0)
      ..lineTo(-s * .45, 0)
      ..lineTo(-s * .2, -s * .35)
      ..lineTo(s * .45, -s * .35)
      ..lineTo(s * .7, 0)
      ..lineTo(s, 0);

    c.drawPath(path, p);

    c.drawCircle(
      Offset(-s, 0),
      s * .12,
      p,
    );

    c.drawCircle(
      Offset(s, 0),
      s * .12,
      p,
    );
  }

  void _node(
    Canvas c,
    Paint p,
    double s,
  ) {
    final points = [
      Offset(0, -s * .7),
      Offset(-s * .65, s * .4),
      Offset(s * .65, s * .4),
    ];

    for (final point in points) {
      c.drawCircle(
        point,
        s * .13,
        p,
      );
    }

    c.drawLine(points[0], points[1], p);
    c.drawLine(points[0], points[2], p);
    c.drawLine(points[1], points[2], p);
  }

  void _flow(
    Canvas c,
    Paint p,
    double s,
  ) {
    final path = Path()
      ..moveTo(-s * .65, -s * .45)
      ..lineTo(s * .55, 0)
      ..lineTo(-s * .65, s * .45);

    c.drawPath(path, p);

    c.drawCircle(
      Offset(s * .48, 0),
      s * .12,
      p,
    );
  }

  void _fusion(
    Canvas c,
    Paint p,
    double s,
  ) {
    final r = s * .4;

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            -s * .35,
            -s * .35,
          ),
          width: r,
          height: r,
        ),
        Radius.circular(r * .12),
      ),
      p,
    );

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            s * .35,
            -s * .35,
          ),
          width: r,
          height: r,
        ),
        Radius.circular(r * .12),
      ),
      p,
    );

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            -s * .35,
            s * .35,
          ),
          width: r,
          height: r,
        ),
        Radius.circular(r * .12),
      ),
      p,
    );

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            s * .35,
            s * .35,
          ),
          width: r,
          height: r,
        ),
        Radius.circular(r * .12),
      ),
      p,
    );
  }

  void _discover(
    Canvas c,
    Paint p,
    double s,
  ) {
    final box = s * .42;

    final positions = [
      Offset(-s * .42, -s * .42),
      Offset(s * .42, -s * .42),
      Offset(-s * .42, s * .42),
    ];

    for (final position in positions) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: position,
            width: box,
            height: box,
          ),
          Radius.circular(box * .12),
        ),
        p,
      );
    }

    c.drawCircle(
      Offset(s * .35, s * .3),
      s * .3,
      p,
    );

    c.drawLine(
      Offset(
        s * .55,
        s * .5,
      ),
      Offset(
        s * .82,
        s * .77,
      ),
      p,
    );
  }

  void _user(
    Canvas c,
    Paint p,
    double s,
  ) {
    c.drawCircle(
      Offset(0, -s * .35),
      s * .25,
      p,
    );

    final body = Path()
      ..moveTo(
        -s * .6,
        s * .7,
      )
      ..quadraticBezierTo(
        0,
        0,
        s * .6,
        s * .7,
      );

    c.drawPath(body, p);
  }

  void _group(
    Canvas c,
    Paint p,
    double s,
  ) {
    c.drawCircle(
      Offset(0, -s * .35),
      s * .23,
      p,
    );

    c.drawCircle(
      Offset(-s * .55, -s * .2),
      s * .18,
      p,
    );

    c.drawCircle(
      Offset(s * .55, -s * .2),
      s * .18,
      p,
    );

    c.drawArc(
      Rect.fromCenter(
        center: Offset.zero,
        width: s * 1.3,
        height: s * 1.1,
      ),
      math.pi,
      math.pi,
      false,
      p,
    );
  }

  void _lock(
    Canvas c,
    Paint p,
    double s,
  ) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, s * .2),
          width: s * 1.1,
          height: s * .9,
        ),
        Radius.circular(s * .12),
      ),
      p,
    );

    c.drawArc(
      Rect.fromCenter(
        center: Offset(0, -s * .2),
        width: s * .8,
        height: s * .85,
      ),
      math.pi,
      math.pi,
      false,
      p,
    );
  }

  void _bolt(
    Canvas c,
    Paint p,
    double s,
  ) {
    final path = Path()
      ..moveTo(
        s * .15,
        -s,
      )
      ..lineTo(
        -s * .55,
        0,
      )
      ..lineTo(
        -s * .05,
        0,
      )
      ..lineTo(
        -s * .25,
        s,
      )
      ..lineTo(
        s * .65,
        -s * .2,
      )
      ..lineTo(
        s * .15,
        -s * .2,
      )
      ..close();

    c.drawPath(path, p);
  }

  void _diamond(
    Canvas c,
    Paint p,
    double s,
  ) {
    final path = Path()
      ..moveTo(0, -s)
      ..lineTo(s * .7, 0)
      ..lineTo(0, s)
      ..lineTo(-s * .7, 0)
      ..close();

    c.drawPath(path, p);
  }

  void _wave(
    Canvas c,
    Paint p,
    double s,
  ) {
    final path = Path()
      ..moveTo(
        -s,
        0,
      )
      ..cubicTo(
        -s * .65,
        -s * .75,
        -s * .35,
        s * .75,
        0,
        0,
      )
      ..cubicTo(
        s * .35,
        -s * .75,
        s * .65,
        s * .75,
        s,
        0,
      );

    c.drawPath(path, p);
  }

  void _infinity(
    Canvas c,
    Paint p,
    double s,
  ) {
    final path = Path()
      ..moveTo(-s, 0)
      ..cubicTo(
        -s * .55,
        -s * .7,
        -s * .15,
        -s * .7,
        0,
        0,
      )
      ..cubicTo(
        s * .15,
        s * .7,
        s * .55,
        s * .7,
        s,
        0,
      )
      ..cubicTo(
        s * .55,
        -s * .7,
        s * .15,
        -s * .7,
        0,
        0,
      )
      ..cubicTo(
        -s * .15,
        s * .7,
        -s * .55,
        s * .7,
        -s,
        0,
      );

    c.drawPath(path, p);
  }

  void _plus(
    Canvas c,
    Paint p,
    double s,
  ) {
    c.drawLine(
      Offset(-s * .7, 0),
      Offset(s * .7, 0),
      p,
    );

    c.drawLine(
      Offset(0, -s * .7),
      Offset(0, s * .7),
      p,
    );
  }

  void _dots(
    Canvas c,
    Paint p,
    double s,
  ) {
    for (var i = -1; i <= 1; i++) {
      c.drawCircle(
        Offset(
          i * s * .45,
          0,
        ),
        s * .11,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant FunetConversationPatternPainter oldDelegate,
  ) {
    return oldDelegate.config.seed != config.seed ||
        oldDelegate.config.baseColor != config.baseColor ||
        oldDelegate.config.accentColor != config.accentColor ||
        oldDelegate.config.density != config.density;
  }
}
