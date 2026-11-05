import 'dart:math' as math;

/// Limites UI Fusion (local compris). Le média réel est simulé — pas de WebRTC.
abstract final class FunetCallParticipantLimits {
  static const int mobileVideoTotal = 7;
  static const int audioTotal = 15;
  static const int desktopVideoTotal = 15;

  /// Seuil largeur « PC / tablette large » (aligné FusionCallPage).
  static const double desktopBreakpoint = 700;

  /// Capacité d’affichage / d’invitation selon mode + largeur.
  static int resolve({
    required bool isVideo,
    required double width,
  }) {
    if (!isVideo) return audioTotal;
    return width >= desktopBreakpoint ? desktopVideoTotal : mobileVideoTotal;
  }
}

/// Disposition adaptative des participants (appels vidéo, Fusion, vocal groupe).
///
/// Calcule colonnes / lignes / mode pour remplir la surface disponible
/// sans grands vides ni cases pour des participants inexistants.
class FunetCallLayout {
  const FunetCallLayout({
    required this.mode,
    required this.cols,
    required this.rows,
  });

  final FunetCallLayoutMode mode;
  final int cols;
  final int rows;

  /// [participantCount] inclut l’utilisateur local.
  /// [isVideo] : false → grille audio scrollable (max 15).
  static FunetCallLayout resolve({
    required int participantCount,
    required double width,
    required double height,
    bool includeLocal = true,
    bool isVideo = true,
  }) {
    final count = math.max(1, participantCount);
    final remote = includeLocal ? math.max(0, count - 1) : count;
    final desktop = width >= FunetCallParticipantLimits.desktopBreakpoint;

    // —— Audio : grille adaptative (tous les profils, scroll si besoin) ——
    if (!isVideo) {
      final best = _bestGrid(count, width, height);
      return FunetCallLayout(
        mode: FunetCallLayoutMode.audioGrid,
        cols: best.cols,
        rows: best.rows,
      );
    }

    // —— Vidéo PC : scène + bande latérale ——
    if (desktop) {
      return const FunetCallLayout(
        mode: FunetCallLayoutMode.speakerSideRail,
        cols: 1,
        rows: 1,
      );
    }

    // —— Vidéo mobile ——
    // 1 distant (+ local) → PIP historique (plein cadre + pastille).
    if (includeLocal && remote == 1 && count == 2) {
      return const FunetCallLayout(
        mode: FunetCallLayoutMode.pipFocus,
        cols: 1,
        rows: 1,
      );
    }

    if (count == 1) {
      return const FunetCallLayout(
        mode: FunetCallLayoutMode.speakerTopGrid,
        cols: 1,
        rows: 1,
      );
    }

    // Locuteur en haut + grille secondaires (max 2×3 → 6 + local = 7).
    final others = math.max(0, count - 1);
    final cols = others <= 1
        ? 1
        : others == 2
            ? 2
            : 3;
    final rows = others == 0 ? 1 : (others / cols).ceil().clamp(1, 2);
    return FunetCallLayout(
      mode: FunetCallLayoutMode.speakerTopGrid,
      cols: cols,
      rows: rows,
    );
  }

  /// Colonnes pour une grille de [othersCount] secondaires (mobile vidéo).
  static int secondaryGridCols(int othersCount) {
    if (othersCount <= 1) return 1;
    if (othersCount == 2) return 2;
    return 3;
  }

  static ({int cols, int rows}) _bestGrid(
    int count,
    double width,
    double height,
  ) {
    if (count <= 0) return (cols: 1, rows: 1);
    if (count == 1) return (cols: 1, rows: 1);

    final landscape = width >= height;
    final maxCols = width >= 1100
        ? 5
        : width >= 800
            ? 4
            : width >= 520
                ? (landscape ? 4 : 3)
                : (landscape ? 3 : 2);

    var bestCols = 1;
    var bestScore = double.infinity;

    for (var cols = 1; cols <= math.min(count, maxCols); cols++) {
      final rows = (count / cols).ceil();
      final cellW = width / cols;
      final cellH = height / rows;
      if (cellW <= 0 || cellH <= 0) continue;

      final aspect = cellW / cellH;
      final empty = cols * rows - count;
      final score =
          (aspect - 1.15).abs() * 2.0 + empty * 0.5 + (rows - cols).abs() * 0.1;
      if (score < bestScore) {
        bestScore = score;
        bestCols = cols;
      }
    }

    return (cols: bestCols, rows: (count / bestCols).ceil());
  }
}

enum FunetCallLayoutMode {
  /// Grille uniforme (legacy / fallback).
  grid,

  /// Distant plein cadre + local en pastille (1:1 mobile).
  pipFocus,

  /// 3 participants : deux en haut, un en bas (legacy).
  gridTwoPlusOne,

  /// Mobile vidéo : locuteur en grande case + grille 2×3 max pour les autres.
  speakerTopGrid,

  /// Audio : grille adaptative avatars (scroll si besoin).
  audioGrid,

  /// PC vidéo : scène principale + bande / rail secondaire.
  speakerSideRail,
}
