import 'dart:math' as math;

/// Disposition adaptative des participants (appels vidéo, Fusion, vocal groupe).
///
/// Calcule colonnes / lignes / mode PIP pour remplir la surface disponible
/// sans grands vides ni cases disproportionnées.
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
  /// [remoteCount] = participants distants (total − 1 si local présent).
  static FunetCallLayout resolve({
    required int participantCount,
    required double width,
    required double height,
    bool includeLocal = true,
  }) {
    final count = math.max(1, participantCount);
    final remote = includeLocal ? math.max(0, count - 1) : count;

    // 1 distant (+ local) → plein écran distant + PIP local.
    if (includeLocal && remote == 1 && count == 2) {
      return const FunetCallLayout(
        mode: FunetCallLayoutMode.pipFocus,
        cols: 1,
        rows: 1,
      );
    }

    // Solo local.
    if (count == 1) {
      return const FunetCallLayout(
        mode: FunetCallLayoutMode.grid,
        cols: 1,
        rows: 1,
      );
    }

    // 2 distants (+ local) = 3 → layout 2 + 1 (dernière ligne étirée).
    if (count == 3) {
      return const FunetCallLayout(
        mode: FunetCallLayoutMode.gridTwoPlusOne,
        cols: 2,
        rows: 2,
      );
    }

    // 4 → grille 2×2.
    if (count == 4) {
      return const FunetCallLayout(
        mode: FunetCallLayoutMode.grid,
        cols: 2,
        rows: 2,
      );
    }

    final best = _bestGrid(count, width, height);
    return FunetCallLayout(
      mode: FunetCallLayoutMode.grid,
      cols: best.cols,
      rows: best.rows,
    );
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
      // Ratio vidéo cible ~1.25, peu de cases vides, grille équilibrée.
      final score =
          (aspect - 1.25).abs() * 2.2 + empty * 0.4 + (rows - cols).abs() * 0.1;
      if (score < bestScore) {
        bestScore = score;
        bestCols = cols;
      }
    }

    return (cols: bestCols, rows: (count / bestCols).ceil());
  }
}

enum FunetCallLayoutMode {
  /// Grille uniforme.
  grid,

  /// Distant plein cadre + local en pastille (coin inférieur gauche).
  pipFocus,

  /// 3 participants : deux en haut, un en bas centré/élargi.
  gridTwoPlusOne,
}
