import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/navigation/funet_bottom_bar_visibility.dart';

void main() {
  final bar = FunetBottomBarVisibility.instance;

  setUp(() {
    bar.debugResetForHomeScrollTests();
  });

  test('état initial Home — barre visible, cumul à zéro', () {
    expect(bar.isVisible, isTrue);
    expect(bar.autoHideActive, isTrue);
    expect(bar.debugAccumulatedDelta, 0);
  });

  test('petit scroll vers le haut — barre reste masquée', () {
    bar.debugApplyHomeScrollDelta(30);
    bar.debugApplyHomeScrollDelta(30);
    expect(bar.isVisible, isFalse);

    bar.debugApplyHomeScrollDelta(-20);
    bar.debugApplyHomeScrollDelta(-20);
    expect(bar.isVisible, isFalse);
    expect(
      bar.debugAccumulatedDelta.abs(),
      lessThan(FunetBottomBarVisibility.showThreshold),
    );
  });

  test('cumul insuffisant — aucune réapparition prématurée', () {
    bar.debugApplyHomeScrollDelta(FunetBottomBarVisibility.hideThreshold);
    expect(bar.isVisible, isFalse);

    bar.debugApplyHomeScrollDelta(
      -(FunetBottomBarVisibility.showThreshold - 1),
    );
    expect(bar.isVisible, isFalse);
  });

  test('seuil de réapparition atteint — barre visible', () {
    bar.debugApplyHomeScrollDelta(60);
    expect(bar.isVisible, isFalse);

    bar.debugApplyHomeScrollDelta(-50);
    bar.debugApplyHomeScrollDelta(-50);
    expect(bar.isVisible, isTrue);
  });

  test('scroll descendant cumulé — barre masquée', () {
    expect(bar.isVisible, isTrue);
    bar.debugApplyHomeScrollDelta(20);
    expect(bar.isVisible, isTrue);
    bar.debugApplyHomeScrollDelta(20);
    expect(bar.isVisible, isTrue);
    bar.debugApplyHomeScrollDelta(20);
    expect(bar.isVisible, isFalse);
  });

  test('retour en haut (pixels <= 0) — barre visible', () {
    bar.debugApplyHomeScrollDelta(80);
    expect(bar.isVisible, isFalse);

    bar.debugApplyHomeScrollDelta(-5, pixels: 0);
    expect(bar.isVisible, isTrue);
    expect(bar.debugAccumulatedDelta, 0);
  });

  test('changement de direction — accumulation cohérente', () {
    bar.debugApplyHomeScrollDelta(40);
    expect(bar.isVisible, isTrue);
    expect(bar.debugAccumulatedDelta, 40);

    bar.debugApplyHomeScrollDelta(-30);
    expect(bar.isVisible, isTrue);
    expect(bar.debugAccumulatedDelta, -30);

    bar.debugApplyHomeScrollDelta(40);
    expect(bar.debugAccumulatedDelta, 40);
    expect(bar.isVisible, isTrue);

    bar.debugApplyHomeScrollDelta(20);
    expect(bar.isVisible, isFalse);
  });

  test('idle — remet le cumul sans changer la visibilité', () {
    bar.debugApplyHomeScrollDelta(40);
    expect(bar.debugAccumulatedDelta, 40);
    expect(bar.isVisible, isTrue);

    bar.debugApplyHomeScrollIdle();
    expect(bar.debugAccumulatedDelta, 0);
    expect(bar.isVisible, isTrue);
  });

  test('idle après masquage — cumul remis, barre reste masquée', () {
    bar.debugApplyHomeScrollDelta(80);
    expect(bar.isVisible, isFalse);

    bar.debugApplyHomeScrollIdle();
    expect(bar.isVisible, isFalse);
    expect(bar.debugAccumulatedDelta, 0);
  });

  test('seuils configurés — show > hide', () {
    expect(
      FunetBottomBarVisibility.showThreshold,
      greaterThan(FunetBottomBarVisibility.hideThreshold),
    );
    expect(
      FunetBottomBarVisibility.scrollThreshold,
      FunetBottomBarVisibility.hideThreshold,
    );
  });
}
