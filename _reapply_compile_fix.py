from pathlib import Path

edited = []

# 1) jarvis_api_client.dart
p = Path('lib/core/jarvis/jarvis_api_client.dart')
t = p.read_text(encoding='utf-8')
if 'Uri get _commandUri' not in t:
    t = t.replace(
        "  Uri _uri(String path) => Uri.parse('$_base$path');\n",
        "  Uri _uri(String path) => Uri.parse('$_base$path');\n\n"
        "  Uri get _commandUri => _uri('/jarvis/command');\n",
        1,
    )
    edited.append(str(p))

old_wake = """  Future<Map<String, dynamic>?> checkWakeWord({
    required String userId,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/voice/wake'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'userId': userId}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }"""
new_wake = """  Future<Map<String, dynamic>?> checkWakeWord({
    String? userId,
    required String text,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/voice/wake'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              if (userId != null) 'userId': userId,
              'text': text,
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }"""
if old_wake in t:
    t = t.replace(old_wake, new_wake, 1)

old_search = """  Future<Map<String, dynamic>?> searchMemory({
    required String userId,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/memory/search'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'userId': userId}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }"""
new_search = """  Future<Map<String, dynamic>?> searchMemory({
    required String userId,
    String query = '',
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/memory/search'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'userId': userId, 'query': query}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }"""
if old_search in t:
    t = t.replace(old_search, new_search, 1)

old_ma = """  Future<Map<String, dynamic>?> memoryAssist({
    required String userId,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/memory/assist'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'userId': userId}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }"""
new_ma = """  Future<Map<String, dynamic>?> memoryAssist({
    required String userId,
    String text = '',
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/memory/assist'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'userId': userId, 'text': text}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }"""
if old_ma in t:
    t = t.replace(old_ma, new_ma, 1)

old_sv = """  Future<Map<String, dynamic>?> startVoiceSession({
    required String userId,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/voice/session/start'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'userId': userId}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }"""
new_sv = """  Future<Map<String, dynamic>?> startVoiceSession({
    required String userId,
    String locale = 'fr_FR',
    bool alwaysOnPrepared = false,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/voice/session/start'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': userId,
              'locale': locale,
              'alwaysOnPrepared': alwaysOnPrepared,
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }"""
if old_sv in t:
    t = t.replace(old_sv, new_sv, 1)

p.write_text(t, encoding='utf-8')
print('jarvis_api_client ok', 'Uri get _commandUri' in t)

# 2) FunetHeroTags
Path('lib/core/navigation/funet_hero_tags.dart').write_text(
    "/// Tags Hero partages (avatars / medias) — navigation douce FUNET.\n"
    "abstract final class FunetHeroTags {\n"
    "  static String avatar(String userId, {String? scope}) {\n"
    "    if (scope == null || scope.isEmpty) return 'funet-avatar-$userId';\n"
    "    return 'funet-avatar-$userId-$scope';\n"
    "  }\n\n"
    "  static String media(String publicationId) => 'funet-media-$publicationId';\n\n"
    "  static String profileCover(String userId) => 'funet-cover-$userId';\n"
    "}\n",
    encoding='utf-8',
)
edited.append('lib/core/navigation/funet_hero_tags.dart')

# 3) FunetAvatar heroTag
p = Path('lib/core/widgets/funet_avatar.dart')
t = p.read_text(encoding='utf-8')
if 'this.heroTag' not in t:
    t = t.replace(
        """  const FunetAvatar({
    super.key,
    this.imageUrl,
    this.userId,
    this.size = FunetAvatarSizes.m,
    this.borderColor,
    this.borderWidth = 0,
    this.onTap,
    this.interactive,
    this.semanticLabel,
  });

  final String? imageUrl;""",
        """  const FunetAvatar({
    super.key,
    this.imageUrl,
    this.userId,
    this.size = FunetAvatarSizes.m,
    this.borderColor,
    this.borderWidth = 0,
    this.onTap,
    this.interactive,
    this.semanticLabel,
    this.heroTag,
  });

  final String? imageUrl;""",
        1,
    )
    t = t.replace(
        "  final String? semanticLabel;\n\n  @override",
        "  final String? semanticLabel;\n\n  /// Optional Hero tag for shared-element transitions.\n  final Object? heroTag;\n\n  @override",
        1,
    )
    old_sem = """    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel ?? 'Avatar',
      child: avatar,
    );"""
    new_sem = """    Widget result = Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel ?? 'Avatar',
      child: avatar,
    );
    final tag = widget.heroTag;
    if (tag != null) {
      result = Hero(tag: tag, child: result);
    }
    return result;"""
    t = t.replace(old_sem, new_sem, 1)
    t = t.replace(
        """  const FunetInteractiveAvatar({
    super.key,
    super.imageUrl,
    super.userId,
    super.size,
    super.borderColor,
    super.borderWidth,
    super.onTap,
    super.semanticLabel,
  }) : super(interactive: true);""",
        """  const FunetInteractiveAvatar({
    super.key,
    super.imageUrl,
    super.userId,
    super.size,
    super.borderColor,
    super.borderWidth,
    super.onTap,
    super.semanticLabel,
    super.heroTag,
  }) : super(interactive: true);""",
        1,
    )
    p.write_text(t, encoding='utf-8')
    edited.append(str(p))

# 4) photo_video_models
Path('lib/features/publish/photo_video/photo_video_models.dart').write_text('''import 'dart:typed_data';

enum PhotoVideoTransition { fade, slide, zoom, soft }

enum PhotoVideoMotion {
  none,
  zoomIn,
  zoomOut,
  panLeft,
  panRight,
  panUp,
  panDown,
  auto,
}

enum PhotoVideoAudioSource { none, device, recorded, catalog }

class PhotoVideoSlide {
  PhotoVideoSlide({
    required this.id,
    List<int>? imageBytes,
    Uint8List? bytes,
    this.networkUrl,
    this.duration = const Duration(seconds: 3),
    this.motion = PhotoVideoMotion.auto,
    this.transition = PhotoVideoTransition.soft,
  }) : imageBytes = bytes ?? imageBytes ?? const <int>[],
       bytes = bytes ??
           (imageBytes != null ? Uint8List.fromList(imageBytes) : null);

  final String id;
  final List<int> imageBytes;
  final Uint8List? bytes;
  final String? networkUrl;
  Duration duration;
  PhotoVideoMotion motion;
  PhotoVideoTransition transition;
}

class PhotoVideoTrack {
  const PhotoVideoTrack({
    required this.id,
    required this.title,
    this.artist = '',
    this.duration = const Duration(seconds: 30),
    this.source = PhotoVideoAudioSource.catalog,
    this.assetPath,
  });

  final String id;
  final String title;
  final String artist;
  final Duration duration;
  final PhotoVideoAudioSource source;
  final String? assetPath;
}

class PhotoVideoProject {
  PhotoVideoProject({
    required this.id,
    required this.slides,
    this.track,
    this.caption = '',
    this.transition = PhotoVideoTransition.soft,
    this.publishedClipId,
  });

  final String id;
  List<PhotoVideoSlide> slides;
  PhotoVideoTrack? track;
  String caption;
  PhotoVideoTransition transition;
  String? publishedClipId;

  String get coverUrl {
    for (final s in slides) {
      if (s.networkUrl != null && s.networkUrl!.isNotEmpty) {
        return s.networkUrl!;
      }
    }
    return '';
  }

  Duration get totalDuration {
    var ms = 0;
    for (final s in slides) {
      ms += s.duration.inMilliseconds;
    }
    return Duration(milliseconds: ms.clamp(2000, 60000));
  }

  PhotoVideoProject copy() => PhotoVideoProject(
        id: id,
        slides: List<PhotoVideoSlide>.from(slides),
        track: track,
        caption: caption,
        transition: transition,
        publishedClipId: publishedClipId,
      );
}
''', encoding='utf-8')
edited.append('lib/features/publish/photo_video/photo_video_models.dart')

# 5) catalog
p = Path('lib/features/publish/photo_video/photo_video_catalog.dart')
t = p.read_text(encoding='utf-8')
t = t.replace(
    """  static void syncSlidesToRhythm(List<PhotoVideoSlide> slides) {
    for (final s in slides) {
      s.duration = const Duration(milliseconds: 2200);
    }
  }""",
    """  static void syncSlidesToRhythm(
    List<PhotoVideoSlide> slides, [
    PhotoVideoTrack? track,
  ]) {
    if (track != null) {
      syncSlidesToTrack(slides, track);
      return;
    }
    for (final s in slides) {
      s.duration = const Duration(milliseconds: 2200);
    }
  }""",
)
p.write_text(t, encoding='utf-8')
edited.append(str(p))

# 6) FlowMockData
p = Path('lib/core/data/flow_mock_data.dart')
t = p.read_text(encoding='utf-8')
old = """  static String addPhotoVideoClip({
    required String projectId,
    required String author,
    required String caption,
    required String mediaUrl,
    int durationSeconds = 24,
  }) {
    final id = 'pv-clip-$projectId';
    _dynamicShortLives.removeWhere((c) => c.id == id);
    _dynamicShortLives.insert(
      0,
      FlowClip(
        id: id,
        type: FlowClipType.shortVideo,
        mediaUrl: mediaUrl.isEmpty
            ? 'https://picsum.photos/seed/$id/1080/1920'
            : mediaUrl,"""
new = """  static String addPhotoVideoClip({
    required String projectId,
    required String author,
    required String caption,
    String mediaUrl = '',
    String? coverUrl,
    int durationSeconds = 24,
  }) {
    final resolved = (coverUrl != null && coverUrl.isNotEmpty)
        ? coverUrl
        : mediaUrl;
    final id = 'pv-clip-$projectId';
    _dynamicShortLives.removeWhere((c) => c.id == id);
    _dynamicShortLives.insert(
      0,
      FlowClip(
        id: id,
        type: FlowClipType.shortVideo,
        mediaUrl: resolved.isEmpty
            ? 'https://picsum.photos/seed/$id/1080/1920'
            : resolved,"""
if old in t:
    t = t.replace(old, new, 1)
    p.write_text(t, encoding='utf-8')
    edited.append(str(p))
else:
    print('WARN addPhotoVideoClip not found')

# 7) TendanceMockData
p = Path('lib/core/data/tendance_mock_data.dart')
t = p.read_text(encoding='utf-8')
needle = '  static List<TendancePublication> immersiveFor(String topicId) {'
insert = """  /// Fil Decouvrir : publications pour une categorie (sans sujet intermediaire).
  static List<TendancePublication> publicationsForDiscover({
    required TendanceCategory category,
  }) {
    final topicIds = filteredTopics(category: category).map((t) => t.id).toSet();
    if (topicIds.isEmpty) {
      return List<TendancePublication>.from(publications);
    }
    return publications.where((p) => topicIds.contains(p.topicId)).toList();
  }

"""
if 'publicationsForDiscover' not in t and needle in t:
    t = t.replace(needle, insert + needle, 1)
    p.write_text(t, encoding='utf-8')
    edited.append(str(p))

# 8) ActionGateway
Path('packages/jarvis_sdk/lib/action/action_gateway.dart').write_text('''import 'package:jarvis_sdk/action/action_engine.dart';
import 'package:jarvis_sdk/action/host_actions.dart';
import 'package:jarvis_sdk/engine/action_engine.dart';
import 'package:jarvis_sdk/models/jarvis_models.dart';

/// Passerelle d'actions host — prepare + execute via [HostActions].
class ActionGateway {
  ActionGateway({
    ActionEngine? preparationEngine,
    HostNavigationBridge? navigationBridge,
    JarvisActionEngine? executionEngine,
    HostActions? hostActions,
  })  : preparationEngine = preparationEngine ?? ActionEngine(),
        bridge = navigationBridge ?? NoopHostNavigationBridge(),
        _hostActions = hostActions,
        executionEngine = executionEngine ??
            JarvisActionEngine(
              funetActions: hostActions ??
                  HostActions(
                    bridge: navigationBridge ?? NoopHostNavigationBridge(),
                  ),
            );

  final ActionEngine preparationEngine;
  final HostNavigationBridge bridge;
  final JarvisActionEngine executionEngine;
  final HostActions? _hostActions;

  HostActions get hostActions =>
      _hostActions ?? HostActions(bridge: bridge);

  JarvisActionPlan prepare(JarvisIntent intent, String rawText) {
    return preparationEngine.prepare(intent, rawText);
  }

  Future<HostActionResult?> dispatchPlan(JarvisActionPlan plan) async {
    return executionEngine.dispatchPlan(plan);
  }

  Future<HostActionResult?> dispatchPrepared(Object plan) async {
    if (plan is JarvisActionPlan) return dispatchPlan(plan);
    return null;
  }
}
''', encoding='utf-8')
edited.append('packages/jarvis_sdk/lib/action/action_gateway.dart')

# 9) JarvisActionEngine
Path('packages/jarvis_sdk/lib/action/action_engine.dart').write_text('''import 'package:jarvis_sdk/action/command_registry.dart';
import 'package:jarvis_sdk/action/host_actions.dart';
import 'package:jarvis_sdk/models/jarvis_models.dart';

/// Moteur d'actions Jarvis (prepare + execute host commands).
class JarvisActionEngine {
  JarvisActionEngine({
    HostActions? funetActions,
  }) : _actions = funetActions ?? HostActions();

  final HostActions _actions;

  JarvisActionPlan planFromText(String text) {
    return const JarvisActionPlan(action: JarvisPreparedAction.none);
  }

  bool isActionable(JarvisActionPlan plan) =>
      plan.action != JarvisPreparedAction.none;

  Future<HostActionResult> executeCommand(HostCommandId id) {
    return _actions.execute(id);
  }

  Future<HostActionResult?> dispatchPlan(JarvisActionPlan plan) async {
    final id = switch (plan.action) {
      JarvisPreparedAction.openHome => HostCommandId.openHome,
      JarvisPreparedAction.openChat => HostCommandId.openChat,
      JarvisPreparedAction.openFlow => HostCommandId.openFlow,
      JarvisPreparedAction.openProfile => HostCommandId.openProfile,
      JarvisPreparedAction.searchUser => HostCommandId.searchUser,
      JarvisPreparedAction.none => null,
    };
    if (id == null) return null;
    final query = plan.payload['query'];
    return _actions.execute(id, searchQuery: query);
  }
}
''', encoding='utf-8')
edited.append('packages/jarvis_sdk/lib/action/action_engine.dart')

# 10) HostActions unknown
p = Path('packages/jarvis_sdk/lib/action/host_actions.dart')
t = p.read_text(encoding='utf-8')
if 'case HostCommandId.unknown:' not in t:
    t = t.replace(
        """        case HostCommandId.searchUser:
          _bridge.openUserSearch(query: searchQuery);
          return HostActionResult.ok(
            commandId: id,
            commandCode: command.code,
            targetPage: 'user_search',
            message: 'J\\'ouvre la recherche utilisateur.',
          );
      }""",
        """        case HostCommandId.searchUser:
          _bridge.openUserSearch(query: searchQuery);
          return HostActionResult.ok(
            commandId: id,
            commandCode: command.code,
            targetPage: 'user_search',
            message: 'J\\'ouvre la recherche utilisateur.',
          );
        case HostCommandId.unknown:
          return HostActionResult.fail(
            commandId: id,
            commandCode: command.code,
            error: 'Commande inconnue',
          );
      }""",
        1,
    )
    p.write_text(t, encoding='utf-8')
    edited.append(str(p))
    print('host_actions unknown case:', 'case HostCommandId.unknown:' in t)

# 11) intelligence_layer null-safe
p = Path('packages/jarvis_sdk/lib/intelligence/intelligence_layer.dart')
t = p.read_text(encoding='utf-8')
old = "        target: actionResult.targetPage ?? intention.suggestedCommand!.name,"
new = "        target: actionResult?.targetPage ?? intention.suggestedCommand!.name,"
if old in t:
    t = t.replace(old, new, 1)
    p.write_text(t, encoding='utf-8')
    edited.append(str(p))

print('EDITED:')
for e in edited:
    print(' ', e)
