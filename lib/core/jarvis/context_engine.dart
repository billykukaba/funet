import 'package:flutter/foundation.dart';
import 'package:funet/core/data/home_mock_data.dart';
import 'package:funet/core/voice/jarvis_voice_config.dart';
import 'package:funet/core/data/live_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/models/post_models.dart';

/// In-memory FUNET runtime state consumed by Jarvis before every response.
class ContextEngine extends ChangeNotifier {
  ContextEngine._();

  static final ContextEngine instance = ContextEngine._();

  String _currentScreen = 'home';
  int _currentTabIndex = 0;

  String? _openProfileId;
  String? _openProfileUsername;
  String? _openConversationId;
  String? _openConversationUsername;
  String? _watchingLiveId;
  String? _watchingLiveTitle;
  String? _openPublicationId;
  String? _openPublicationCaption;

  bool _fusionCallActive = false;
  List<String> _fusionCallParticipants = const [];

  String _userLanguage = 'fr_FR';
  final String _jarvisVoiceMode = JarvisVoiceConfig.jarvisVoiceMode;
  double _voiceSpeechRate = JarvisVoiceConfig.speechRate;
  double _voicePitch = JarvisVoiceConfig.pitch;

  /// Updates navigation / overlay state and recomputes derived FUNET metrics.
  void updateContext({
    String? currentScreen,
    int? currentTabIndex,
    String? openProfileId,
    String? openProfileUsername,
    String? openConversationId,
    String? openConversationUsername,
    String? watchingLiveId,
    String? watchingLiveTitle,
    String? openPublicationId,
    String? openPublicationCaption,
    bool? fusionCallActive,
    List<String>? fusionCallParticipants,
    String? userLanguage,
    double? voiceSpeechRate,
    double? voicePitch,
    bool clearOpenProfile = false,
    bool clearOpenConversation = false,
    bool clearWatchingLive = false,
    bool clearOpenPublication = false,
    bool clearFusionCall = false,
  }) {
    if (currentScreen != null) _currentScreen = currentScreen;
    if (currentTabIndex != null) _currentTabIndex = currentTabIndex;
    if (clearOpenProfile) {
      _openProfileId = null;
      _openProfileUsername = null;
    } else {
      if (openProfileId != null) _openProfileId = openProfileId;
      if (openProfileUsername != null) {
        _openProfileUsername = openProfileUsername;
      }
    }
    if (clearOpenConversation) {
      _openConversationId = null;
      _openConversationUsername = null;
    } else {
      if (openConversationId != null) _openConversationId = openConversationId;
      if (openConversationUsername != null) {
        _openConversationUsername = openConversationUsername;
      }
    }
    if (clearWatchingLive) {
      _watchingLiveId = null;
      _watchingLiveTitle = null;
    } else {
      if (watchingLiveId != null) _watchingLiveId = watchingLiveId;
      if (watchingLiveTitle != null) _watchingLiveTitle = watchingLiveTitle;
    }
    if (clearOpenPublication) {
      _openPublicationId = null;
      _openPublicationCaption = null;
    } else {
      if (openPublicationId != null) _openPublicationId = openPublicationId;
      if (openPublicationCaption != null) {
        _openPublicationCaption = openPublicationCaption;
      }
    }
    if (clearFusionCall) {
      _fusionCallActive = false;
      _fusionCallParticipants = const [];
    } else {
      if (fusionCallActive != null) _fusionCallActive = fusionCallActive;
      if (fusionCallParticipants != null) {
        _fusionCallParticipants = List<String>.from(fusionCallParticipants);
      }
    }
    if (userLanguage != null) _userLanguage = userLanguage;
    if (voiceSpeechRate != null) _voiceSpeechRate = voiceSpeechRate;
    if (voicePitch != null) _voicePitch = voicePitch;

    notifyListeners();
  }

  Map<String, dynamic> getCurrentContext() => Map<String, dynamic>.from(
        getRealtimeState(),
      );

  Map<String, dynamic> getRealtimeState() {
    final publications = MockData.publications;
    final mostLiked = _topPublication(publications, byLikes: true);
    final mostPopular = _topPublication(publications, byLikes: false);

    final unreadSenders = HomeMockData.notifications
        .where((n) => n.category == AlertCategory.messages)
        .map((n) => n.actorUsername)
        .whereType<String>()
        .toList();

    final unreadCount = unreadSenders.length;
    final notificationCount = HomeMockData.notifications.length;

    return {
      'user_id': MockData.currentUser.id,
      'user_name': MockData.currentUser.username,
      'current_screen': _currentScreen,
      'current_tab_index': _currentTabIndex,
      'open_profile_id': _openProfileId,
      'open_profile_username': _openProfileUsername,
      'open_conversation_id': _openConversationId,
      'open_conversation_username': _openConversationUsername,
      'watching_live_id': _watchingLiveId,
      'watching_live_title': _watchingLiveTitle,
      'open_publication_id': _openPublicationId,
      'open_publication_caption': _openPublicationCaption,
      'notification_count': notificationCount,
      'unread_message_count': unreadCount,
      'unread_message_senders': unreadSenders,
      'fusion_call_active': _fusionCallActive,
      'fusion_call_participants': _fusionCallParticipants,
      'most_liked_content': _publicationMap(mostLiked),
      'most_popular_content': _publicationMap(mostPopular),
      'trending_topic':
          HomeMockData.exploreLabel(ExploreCategory.trendingPosts),
      'user_language': _userLanguage,
      'jarvis_voice_mode': _jarvisVoiceMode,
      'voice_speech_rate': _voiceSpeechRate,
      'voice_pitch': _voicePitch,
      'voice_volume': JarvisVoiceConfig.volume,
      'publications': publications.map(_publicationMap).toList(),
      'live_streams': LiveMockData.liveStreams
          .map(
            (l) => {
              'id': l.id,
              'title': l.title,
              'author': l.authorHandle,
              'viewer_count': l.viewerCount,
              'topic': l.topic,
            },
          )
          .toList(),
      'active_users': MockData.chatUsers
          .where((u) => u.online)
          .map((u) => u.username)
          .toList(),
      'notifications': HomeMockData.notifications
          .where((n) => n.jarvisImportant)
          .map((n) => '${n.title}: ${n.body}')
          .toList(),
    };
  }

  void clearContext() {
    _currentScreen = 'home';
    _currentTabIndex = 0;
    _openProfileId = null;
    _openProfileUsername = null;
    _openConversationId = null;
    _openConversationUsername = null;
    _watchingLiveId = null;
    _watchingLiveTitle = null;
    _openPublicationId = null;
    _openPublicationCaption = null;
    _fusionCallActive = false;
    _fusionCallParticipants = const [];
    notifyListeners();
  }

  /// Human-readable location for Jarvis voice replies.
  String locationDescription() {
    if (_watchingLiveId != null && _watchingLiveTitle != null) {
      return 'Tu regardes actuellement le live « $_watchingLiveTitle ».';
    }
    if (_openConversationUsername != null) {
      return 'Tu es dans la conversation avec $_openConversationUsername.';
    }
    if (_openProfileUsername != null) {
      return 'Tu consultes le profil de $_openProfileUsername.';
    }
    if (_openPublicationCaption != null) {
      final short = _openPublicationCaption!.split('\n').first;
      return 'Tu consultes la publication « $short ».';
    }
    if (_fusionCallActive && _fusionCallParticipants.isNotEmpty) {
      return 'Tu es en appel Fusion avec ${_fusionCallParticipants.join(', ')}.';
    }
    return 'Tu es actuellement dans ${_screenLabel(_currentScreen)}.';
  }

  static String screenForTab(int index) {
    switch (index) {
      case 0:
        return 'home';
      case 1:
        return 'flow';
      case 2:
        return 'discover';
      case 3:
        return 'chat';
      case 4:
        return 'fusion';
      case 5:
        return 'me';
      default:
        return 'home';
    }
  }

  static String _screenLabel(String screen) {
    switch (screen) {
      case 'home':
        return 'Home';
      case 'flow':
        return 'Flow';
      case 'discover':
        return 'Découvrir';
      case 'chat':
        return 'Chat';
      case 'fusion':
        return 'Fusion';
      case 'me':
        return 'Moi';
      case 'jarvis':
        return 'l\'espace Jarvis';
      default:
        return screen;
    }
  }

  static Publication _topPublication(
    List<Publication> publications, {
    required bool byLikes,
  }) {
    return publications.reduce(
      (a, b) => (byLikes ? a.likes > b.likes : a.views > b.views) ? a : b,
    );
  }

  static Map<String, dynamic> _publicationMap(Publication p) {
    return {
      'id': p.id,
      'author': p.authorName,
      'caption': p.caption,
      'likes': p.likes,
      'views': p.views,
      'type': p.type.name,
    };
  }
}
