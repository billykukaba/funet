import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/features/auth/assistance/auth_assistant.dart';

void main() {
  const engine = LocalAuthAssistantEngine();

  test('detects create account intent (fr)', () {
    final r = engine.respond(
      'Je veux créer un compte',
      locale: AuthAssistantLocale.fr,
    );
    expect(r.intent, AuthAssistantIntent.createAccount);
    expect(r.suggestedAction, 'open_create_account');
  });

  test('detects login intent (en)', () {
    final r = engine.respond(
      'how do I sign in',
      locale: AuthAssistantLocale.enUs,
    );
    expect(r.intent, AuthAssistantIntent.login);
  });

  test('locale resolve maps language codes', () {
    expect(
      AuthAssistantLocale.resolve(const Locale('sw')),
      AuthAssistantLocale.sw,
    );
    expect(
      AuthAssistantLocale.resolve(const Locale('en', 'US')),
      AuthAssistantLocale.enUs,
    );
  });

  test('describeScreen returns read intent', () {
    final r = engine.describeScreen(const AuthAssistantContext());
    expect(r.intent, AuthAssistantIntent.readScreen);
  });
}
