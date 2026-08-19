import 'package:flutter/foundation.dart';
import 'package:funet/core/publications/funet_publication_kind.dart';

/// File d’attente host : JARVIS a demandé si la pub est importante.
class JarvisPublicationInsightStore extends ChangeNotifier {
  JarvisPublicationInsightStore._();

  static final JarvisPublicationInsightStore instance =
      JarvisPublicationInsightStore._();

  FunetPublicationContext? _pendingImportance;

  FunetPublicationContext? get pendingImportance => _pendingImportance;

  void setPendingImportance(FunetPublicationContext ctx) {
    _pendingImportance = ctx;
    notifyListeners();
  }

  void clear() {
    if (_pendingImportance == null) return;
    _pendingImportance = null;
    notifyListeners();
  }
}
