import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_online_ring.dart';
import 'package:funet/core/widgets/funet_premium_profile_ring.dart';
import 'package:funet/core/widgets/funet_profile_ring.dart';
import 'package:funet/features/chat/presentation/widgets/funet_chat_status_strip.dart';
import 'package:funet/features/story/presentation/widgets/funet_status_strip.dart';

const _kTinyPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

final Uint8List _png =
    Uri.parse('data:image/png;base64,$_kTinyPngBase64').data!.contentAsBytes();

Widget _photo({double size = 40}) => ColoredBox(
      color: const Color(0xFF123456),
      child: SizedBox(width: size, height: size),
    );

Future<ByteData> _paint(
  WidgetTester tester,
  CustomPainter painter, {
  double dim = 64,
}) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    Center(
      child: RepaintBoundary(
        key: key,
        child: CustomPaint(
          size: Size(dim, dim),
          painter: painter,
        ),
      ),
    ),
  );
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final data = await tester.runAsync(() async {
    final image = await boundary.toImage();
    return image.toByteData(format: ui.ImageByteFormat.rawRgba);
  });
  return data!;
}

int _alphaAt(ByteData data, int dim, int x, int y) {
  return data.getUint8((y * dim + x) * 4 + 3);
}

void main() {
  group('FunetProfileRing — système unique', () {
    testWidgets('profil avec statut → state status', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FunetProfileRing(
              size: 48,
              state: FunetProfileRingState.status,
              child: _photo(),
            ),
          ),
        ),
      );
      final ring = tester.widget<FunetProfileRing>(find.byType(FunetProfileRing));
      expect(ring.state, FunetProfileRingState.status);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('profil sans statut → state profile (pas none)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FunetProfileRing(
              size: 48,
              state: FunetProfileRingState.profile,
              child: _photo(),
            ),
          ),
        ),
      );
      expect(
        tester.widget<FunetProfileRing>(find.byType(FunetProfileRing)).state,
        FunetProfileRingState.profile,
      );
    });

    testWidgets('online → pastille ; offline → aucune', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                FunetProfileRing(
                  size: 48,
                  online: true,
                  child: _photo(),
                ),
                FunetProfileRing(
                  size: 48,
                  online: false,
                  child: _photo(),
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('funet-status-online')), findsOneWidget);
    });

    testWidgets('status + online : anneau + pastille', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FunetProfileRing(
              size: 56,
              state: FunetProfileRingState.status,
              online: true,
              hasUnreadStatus: true,
              child: _photo(),
            ),
          ),
        ),
      );
      final ring = tester.widget<FunetProfileRing>(find.byType(FunetProfileRing));
      expect(ring.state, FunetProfileRingState.status);
      expect(ring.online, isTrue);
      expect(find.byKey(const ValueKey('funet-status-online')), findsOneWidget);
    });

    testWidgets('votre profil : même composant + badge +', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FunetProfileRing(
              size: 72,
              state: FunetProfileRingState.status,
              showAdd: true,
              onAddTap: () => taps++,
              child: _photo(size: 60),
            ),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('funet-status-plus')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('funet-status-plus')));
      expect(taps, 1);
      expect(find.byKey(const ValueKey('funet-status-online')), findsNothing);
    });

    testWidgets('petit et grand avatar — géométrie proportionnelle',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                FunetProfileRing(
                  key: const ValueKey('small'),
                  size: 28,
                  state: FunetProfileRingState.status,
                  child: _photo(size: 20),
                ),
                FunetProfileRing(
                  key: const ValueKey('large'),
                  size: 92,
                  state: FunetProfileRingState.status,
                  child: _photo(size: 80),
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byKey(const ValueKey('small'))),
          const Size(28, 28));
      expect(tester.getSize(find.byKey(const ValueKey('large'))),
          const Size(92, 92));
      expect(tester.takeException(), isNull);
    });

    testWidgets('responsive web 320 / 1400 sans overflow', (tester) async {
      for (final w in [320.0, 1400.0]) {
        await tester.binding.setSurfaceSize(Size(w, 800));
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: FunetProfileRing(
                size: 48,
                state: FunetProfileRingState.profile,
                online: true,
                child: _photo(),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
      addTearDown(() => tester.binding.setSurfaceSize(null));
    });

    test('un seul bleu FUNET, pas de dégradé', () {
      expect(FunetPremiumRingPainter.funetBlue, FunetStatusRingPainter.funetBlue);
      expect(FunetPremiumRingPainter.funetBlue, const Color(0xFF168CFF));
    });

    testWidgets('cercle complet, centre vide, halo discret', (tester) async {
      const dim = 64.0;
      final data = await _paint(
        tester,
        const FunetPremiumRingPainter(
          progress: 0,
          animated: false,
          status: false,
        ),
        dim: dim,
      );
      final d = dim.toInt();
      expect(_alphaAt(data, d, 32, 2), greaterThan(40), reason: 'anneau');
      expect(_alphaAt(data, d, 32, 32), 0, reason: 'centre');
      expect(_alphaAt(data, d, 32, 61), greaterThan(40), reason: 'bas fermé');
      expect(_alphaAt(data, d, 0, 0), lessThan(20), reason: 'coin extérieur calme');
    });

    testWidgets('profil fixe, statut animé très lentement', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FunetProfileRing(
              size: 52,
              state: FunetProfileRingState.profile,
              child: _photo(),
            ),
          ),
        ),
      );
      await tester.pump();
      final profile = tester.widget<FunetPremiumProfileRing>(
        find.byType(FunetPremiumProfileRing),
      );
      expect(profile.animated, isFalse);
      expect(tester.binding.transientCallbackCount, 0);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FunetProfileRing(
              size: 56,
              state: FunetProfileRingState.status,
              child: _photo(),
            ),
          ),
        ),
      );
      await tester.pump();
      final status = tester.widget<FunetPremiumProfileRing>(
        find.byType(FunetPremiumProfileRing),
      );
      expect(status.animated, isTrue);
      expect(status.status, isTrue);
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      await tester.pump(const Duration(milliseconds: 700));
      expect(tester.takeException(), isNull);
    });

    testWidgets('pastille online reste verte', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FunetProfileRing(
              size: 48,
              online: true,
              child: _photo(),
            ),
          ),
        ),
      );
      final dot = tester.widget<Container>(
        find.byKey(const ValueKey('funet-status-online')),
      );
      final decoration = dot.decoration! as BoxDecoration;
      expect(decoration.color, FunetColorRoles.onlineState);
      expect(decoration.color, isNot(FunetPremiumRingPainter.funetBlue));
    });

    testWidgets('plusieurs profils ne se chevauchent pas', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                for (var i = 0; i < 3; i++)
                  FunetProfileRing(
                    key: ValueKey('ring-$i'),
                    size: 40,
                    state: i == 1
                        ? FunetProfileRingState.status
                        : FunetProfileRingState.profile,
                    child: _photo(size: 32),
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      final rects = [
        for (var i = 0; i < 3; i++)
          tester.getRect(find.byKey(ValueKey('ring-$i'))),
      ];
      expect(rects[0].right, lessThanOrEqualTo(rects[1].left));
      expect(rects[1].right, lessThanOrEqualTo(rects[2].left));
      expect(tester.takeException(), isNull);
    });

    test('resolveState : hasStatus / profil / none', () {
      expect(
        FunetProfileRing.resolveState(hasStatus: true),
        FunetProfileRingState.status,
      );
      expect(
        FunetProfileRing.resolveState(hasStatus: false),
        FunetProfileRingState.profile,
      );
      expect(
        FunetProfileRing.resolveState(hasStatus: false, allowNone: true),
        FunetProfileRingState.none,
      );
    });
  });

  group('FunetAvatar / FunetOnlineRing — surfaces FUNET', () {
    testWidgets('Chat · Home · Flow · Discover · Fusion · Moi via FunetAvatar',
        (tester) async {
      // Un seul composant d'avatar pour toutes les surfaces : le ring
      // sous-jacent doit être FunetProfileRing (pas un painter parallèle).
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                // Chat conversation
                FunetAvatar(
                  key: ValueKey('chat'),
                  imageUrl: null,
                  size: FunetAvatarSizes.l,
                  online: true,
                ),
                // Home author
                FunetAvatar(
                  key: ValueKey('home'),
                  imageUrl: null,
                  size: FunetAvatarSizes.m,
                ),
                // Flow creator
                FunetAvatar(
                  key: ValueKey('flow'),
                  imageUrl: null,
                  size: 40,
                  hasStatus: true,
                ),
                // Discover / Tendance
                FunetAvatar(
                  key: ValueKey('discover'),
                  imageUrl: null,
                  size: FunetAvatarSizes.l,
                ),
                // Fusion participant
                FunetAvatar(
                  key: ValueKey('fusion'),
                  imageUrl: null,
                  size: FunetAvatarSizes.s,
                  online: false,
                ),
                // Moi
                FunetAvatar(
                  key: ValueKey('moi'),
                  imageUrl: null,
                  size: FunetAvatarSizes.profile,
                  showAdd: false,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(FunetProfileRing), findsNWidgets(6));
      expect(find.byType(FunetAvatar), findsNWidgets(6));

      final rings = tester
          .widgetList<FunetProfileRing>(find.byType(FunetProfileRing))
          .toList();
      // Défaut hasStatus=false → profile (ne pas inventer un statut).
      expect(rings[0].state, FunetProfileRingState.profile);
      expect(rings[0].online, isTrue);
      expect(rings[2].state, FunetProfileRingState.status);
      expect(rings[4].online, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('FunetOnlineRing délègue à FunetProfileRing', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FunetOnlineRing(
              size: 40,
              online: true,
              hasStatus: true,
              child: _photo(),
            ),
          ),
        ),
      );
      expect(find.byType(FunetProfileRing), findsOneWidget);
      final ring = tester.widget<FunetProfileRing>(find.byType(FunetProfileRing));
      expect(ring.state, FunetProfileRingState.status);
      expect(ring.online, isTrue);
    });

    testWidgets('Chat Status strip utilise FunetProfileRing', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FunetChatStatusStrip(
              items: [
                FunetChatStatusItem(
                  id: 'me',
                  name: 'Votre statut',
                  avatar: MemoryImage(_png),
                  isYourStatus: true,
                ),
                FunetChatStatusItem(
                  id: 'a',
                  name: 'Léa',
                  avatar: MemoryImage(_png),
                  isOnline: true,
                  hasUnreadStatus: true,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(FunetProfileRing), findsNWidgets(2));
      expect(find.text('Votre statut'), findsOneWidget);
    });

    testWidgets('FunetStatusStrip (Chat) → FunetProfileRing', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: FunetStatusStrip())),
      );
      await tester.pump();
      expect(find.byType(FunetProfileRing), findsWidgets);
      expect(find.byType(FunetChatStatusStrip), findsOneWidget);
    });
  });
}
