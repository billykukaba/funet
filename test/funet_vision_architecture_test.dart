import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/vision/funet_creator_badges.dart';
import 'package:funet/core/vision/funet_invisible_ai.dart';
import 'package:funet/core/vision/funet_space_theme_store.dart';

void main() {
  test('conversation theme does not alter chat global or other spaces', () {
    final themes = FunetSpaceThemeStore.instance;
    final bg = FunetBackgroundStore.instance;

    final chatBefore = bg.resolved(FunetBackgroundScope.chat);
    final homeBefore = bg.resolved(FunetBackgroundScope.home);

    themes.setConversationBackground(
      'user_a',
      const FunetBackgroundConfig(
        kind: FunetBackgroundKind.solid,
        solidColor: Color(0xFF112233),
      ),
    );

    final forA = themes.resolvedConversationBackground('user_a');
    expect(forA.solidColor, const Color(0xFF112233));

    // Autre conversation → thème Chat global (pas celui de user_a).
    final forB = themes.resolvedConversationBackground('user_b');
    expect(forB.solidColor, isNot(const Color(0xFF112233)));

    // Espaces inchangés.
    expect(
      bg.resolved(FunetBackgroundScope.chat).solidColor,
      chatBefore.solidColor,
    );
    expect(
      bg.resolved(FunetBackgroundScope.home).solidColor,
      homeBefore.solidColor,
    );

    themes.clearConversationTheme('user_a');
  });

  test('creator badge tiers are multi-level', () {
    expect(
      FunetCreatorBadges.resolveTier(verified: true),
      FunetCreatorBadgeTier.verified,
    );
    expect(
      FunetCreatorBadges.resolveTier(premium: true),
      FunetCreatorBadgeTier.pro,
    );
    expect(
      FunetCreatorBadges.styleFor(FunetCreatorBadgeTier.elite).label,
      'Elite',
    );
  });

  test('invisible AI policy gates surfaces', () {
    expect(
      FunetInvisibleAiPolicy.mayIntervene('home_digest', hasUserValue: true),
      isTrue,
    );
    expect(
      FunetInvisibleAiPolicy.mayIntervene('random_banner', hasUserValue: true),
      isFalse,
    );
    expect(
      FunetInvisibleAiPolicy.mayIntervene('home_digest', hasUserValue: false),
      isFalse,
    );
  });
}
