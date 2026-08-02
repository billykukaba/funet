import 'package:flutter/widgets.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/jarvis/action/funet_actions.dart';

/// Live bridge using [FunetRootNavigation] + optional [BuildContext] for search.
///
/// Wire this from FUNET UI (Root / Jarvis voice space), not from unit tests.
class FunetRootNavigationBridge implements FunetNavigationBridge {
  FunetRootNavigationBridge({BuildContext? context}) : _context = context;

  BuildContext? _context;

  void attachContext(BuildContext context) => _context = context;

  @override
  void openHome() => FunetRootNavigation.goHome();

  @override
  void openChat() => FunetRootNavigation.goChat();

  @override
  void openFlow() => FunetRootNavigation.goFlow();

  @override
  void openProfile() => FunetRootNavigation.goMe();

  @override
  void openUserSearch({String? query}) {
    final ctx = _context;
    if (ctx == null || !ctx.mounted) {
      throw StateError('BuildContext required to open user search');
    }
    FunetInteractions.openSearch(
      ctx,
      scope: FunetSearchScope.home,
      hint: 'Rechercher un utilisateur',
      initialQuery: query,
    );
  }
}
