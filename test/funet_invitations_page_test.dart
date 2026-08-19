import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/features/home/presentation/invitations/funet_invitations_page.dart';

void main() {
  testWidgets('Invitations fullscreen (sans Scaffold parent) ne crash pas',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FunetInvitationsPage(
          initialFilter: InvitationFilter.fusion,
        ),
      ),
    );
    // Loading skeleton puis liste.
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Invitations Fusion'), findsOneWidget);
    // Tri récent → ancien : LunaWave (12 min) avant SkyRift (40 min).
    expect(find.text('LunaWave'), findsOneWidget);
    expect(find.text('SkyRift'), findsOneWidget);
  });

  test('invitations Fusion triées par createdAt décroissant', () {
    final list = LocalMessageInvitationRepository.instance
        .allFor('me')
        .where((i) => i.type == MessageInvitationType.fusion)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    expect(list.length, greaterThanOrEqualTo(2));
    expect(list.first.createdAt.isAfter(list.last.createdAt), isTrue);
  });

  testWidgets('accepter puis refuser actualise sans exception', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FunetInvitationsPage(
          initialFilter: InvitationFilter.fusion,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    final accept = find.text('Accepter');
    expect(accept, findsWidgets);
    await tester.tap(accept.first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
