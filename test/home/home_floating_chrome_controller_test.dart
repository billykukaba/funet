import 'package:flutter_test/flutter_test.dart';
import 'package:funet/features/home/presentation/widgets/home_floating_chrome_controller.dart';

void main() {
  group('HomeFloatingChromeController', () {
    late HomeFloatingChromeController chrome;

    setUp(() {
      chrome = HomeFloatingChromeController();
    });

    tearDown(() {
      chrome.dispose();
    });

    test('starts fully visible', () {
      expect(chrome.opacity, 1.0);
      expect(chrome.absorbsPointers, isTrue);
    });

    test('scroll down fades toward zero', () {
      chrome.applyScroll(pixels: 40, delta: 40);
      expect(chrome.opacity, lessThan(1.0));
      expect(chrome.opacity, greaterThan(0.0));
    });

    test('enough scroll down reaches invisible', () {
      chrome.applyScroll(pixels: 200, delta: 200);
      expect(chrome.opacity, 0.0);
      expect(chrome.absorbsPointers, isFalse);
    });

    test('scroll up restores opacity without needing top', () {
      chrome.applyScroll(pixels: 200, delta: 200);
      expect(chrome.opacity, 0.0);
      chrome.applyScroll(pixels: 120, delta: -80);
      expect(chrome.opacity, greaterThan(0.0));
    });

    test('offset near zero forces full opacity', () {
      chrome.applyScroll(pixels: 200, delta: 200);
      chrome.applyScroll(pixels: 0, delta: -5);
      expect(chrome.opacity, 1.0);
    });

    test('reset restores full opacity', () {
      chrome.applyScroll(pixels: 100, delta: 100);
      chrome.reset();
      expect(chrome.opacity, 1.0);
    });

    test('tiny deltas are ignored (hysteresis)', () {
      chrome.applyScroll(pixels: 20, delta: 20);
      final mid = chrome.opacity;
      chrome.applyScroll(pixels: 20.2, delta: 0.2);
      expect(chrome.opacity, mid);
    });
  });
}
