import 'package:flutter/foundation.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';

/// Deep-links Flow depuis Home (clips / lives) — sans second système de nav.
///
/// [openLive] / [openClip] basculent vers l’onglet Flow et mémorisent l’id.
/// Les callers avec [BuildContext] peuvent aussi ouvrir directement [LiveViewPage].
class FlowDeepLinkStore extends ChangeNotifier {
  FlowDeepLinkStore._();
  static final FlowDeepLinkStore instance = FlowDeepLinkStore._();

  String? _pendingLiveId;
  String? _pendingClipId;

  String? get pendingLiveId => _pendingLiveId;
  String? get pendingClipId => _pendingClipId;

  void openLive(String liveId) {
    _pendingLiveId = liveId;
    notifyListeners();
    FunetRootNavigation.goFlow();
  }

  void openClip(String clipId) {
    _pendingClipId = clipId;
    notifyListeners();
    FunetRootNavigation.goFlow();
  }

  String? takePendingLiveId() {
    final id = _pendingLiveId;
    _pendingLiveId = null;
    return id;
  }

  String? takePendingClipId() {
    final id = _pendingClipId;
    _pendingClipId = null;
    return id;
  }

  void clear() {
    _pendingLiveId = null;
    _pendingClipId = null;
  }
}
