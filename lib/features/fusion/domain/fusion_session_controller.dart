import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:funet/features/fusion/domain/fusion_activity.dart';
import 'package:funet/features/fusion/domain/fusion_communication.dart';
import 'package:funet/features/fusion/domain/fusion_role.dart';
import 'package:funet/features/fusion/domain/fusion_room.dart';
import 'package:funet/features/fusion/domain/fusion_session_participant.dart';
import 'package:funet/features/fusion/domain/fusion_stage_content.dart';

/// Gestionnaire de session Fusion (rooms, stage, rôles, activités) — domaine FUNET local.
///
/// Opérations conceptuelles (futures phases OMNI) :
/// [createBreakoutRoom], [moveParticipant], [closeBreakoutRoom],
/// [addToStage], [removeFromStage],
/// [shareContent], [stopSharing],
/// [startActivity], [stopActivity],
/// [createPoll], [createQuiz], [createTask], [openCollaboration],
/// [setCaptionsEnabled], [setTranslationEnabled], [setPreferredLanguage].
///
/// Pas d'Orchestrator, pas de WebRTC, pas de STT/TTS/traduction réelle.
class FusionSessionController extends ChangeNotifier {
  FusionSessionController({
    required String localDisplayName,
    required List<String> seedParticipantNames,
    String? hostDisplayName,
  }) : localDisplayName = localDisplayName.trim().isEmpty
            ? 'Moi'
            : localDisplayName.trim() {
    _rooms[FusionRoom.mainId] = FusionRoom(
      id: FusionRoom.mainId,
      name: 'Main Room',
      isMain: true,
      createdBy: this.localDisplayName,
    );

    final names = <String>[];
    for (final raw in seedParticipantNames) {
      final n = raw.trim();
      if (n.isEmpty || names.contains(n)) continue;
      names.add(n);
    }
    if (!names.contains(this.localDisplayName)) {
      names.insert(0, this.localDisplayName);
    } else {
      names.remove(this.localDisplayName);
      names.insert(0, this.localDisplayName);
    }

    final hostName = (hostDisplayName?.trim().isNotEmpty == true)
        ? hostDisplayName!.trim()
        : this.localDisplayName;

    for (var i = 0; i < names.length; i++) {
      final name = names[i];
      final isLocal = name == this.localDisplayName;
      final role = name == hostName
          ? FusionRole.host
          : (i == 1 && name != hostName
              ? FusionRole.coHost
              : FusionRole.participant);
      _participants[name] = FusionSessionParticipant(
        id: name,
        displayName: name,
        role: isLocal && name == hostName ? FusionRole.host : role,
        roomId: FusionRoom.mainId,
        isLocal: isLocal,
      );
    }

    // Si le local n'est pas host, s'assurer qu'il a un rôle cohérent.
    final local = _participants[this.localDisplayName];
    if (local != null && hostName != this.localDisplayName) {
      local.role = FusionRole.participant;
    }
    if (_participants[hostName] != null) {
      _participants[hostName]!.role = FusionRole.host;
    }

    _viewingRoomId = FusionRoom.mainId;
    _seedStageForRoom(FusionRoom.mainId);
  }

  final String localDisplayName;

  final Map<String, FusionSessionParticipant> _participants = {};
  final Map<String, FusionRoom> _rooms = {};
  String _viewingRoomId = FusionRoom.mainId;
  int _breakoutSeq = 0;
  int _contentSeq = 0;
  int _activitySeq = 0;
  int _taskSeq = 0;
  int _captionSeq = 0;
  int _contextSeq = 0;
  Timer? _captionSimTimer;

  // Communication intelligence (UI locale / simulée).
  FusionCaptionServiceState _captionState = FusionCaptionServiceState.off;
  FusionTranslationServiceState _translationState =
      FusionTranslationServiceState.off;
  FusionCaptionDisplayMode _captionDisplayMode =
      FusionCaptionDisplayMode.original;
  String _preferredLanguageCode = 'fr';
  double _captionTextScale = 1.0;
  var _showSpeakerInCaptions = true;
  FusionOmniPresenceState _omniPresence =
      FusionOmniPresenceState.available;
  var _omniEnabledForSession = true;
  String? _currentTopic;
  final Map<String, List<FusionCaptionLine>> _captionsByRoom = {};
  final Map<String, List<FusionContextEvent>> _eventsByRoom = {};

  static const _maxCaptionLines = 80;
  static const _maxContextEvents = 40;

  static const _simLines = [
    'Bonjour à tous, bienvenue dans cette Fusion.',
    'On peut commencer par le point design ?',
    'Oui, j’ai une question sur le planning.',
    'On se retrouve vendredi pour la revue.',
    'Décision : on lance le projet lundi.',
    'Alex, peux-tu préparer la maquette ?',
    'Parfait, notons cette tâche.',
    'Le sujet actuel reste la campagne.',
  ];


  // —— Lecture ——

  String get viewingRoomId => _viewingRoomId;

  FusionRoom get viewingRoom =>
      _rooms[_viewingRoomId] ?? _rooms[FusionRoom.mainId]!;

  FusionRoom get mainRoom => _rooms[FusionRoom.mainId]!;

  FusionSessionParticipant? get localParticipant =>
      _participants[localDisplayName];

  FusionRole get localRole =>
      localParticipant?.role ?? FusionRole.participant;

  List<FusionSessionParticipant> get allParticipants =>
      _participants.values.toList(growable: false);

  List<String> get allParticipantNames =>
      allParticipants.map((p) => p.displayName).toList(growable: false);

  List<FusionRoom> get breakoutRooms => _rooms.values
      .where((r) => r.isBreakout && !r.closed)
      .toList(growable: false);

  List<FusionRoom> get openRooms =>
      _rooms.values.where((r) => !r.closed).toList(growable: false);

  List<FusionSessionParticipant> participantsInRoom(String roomId) {
    return _participants.values
        .where((p) => p.roomId == roomId)
        .toList(growable: false);
  }

  int countInRoom(String roomId) =>
      _participants.values.where((p) => p.roomId == roomId).length;

  FusionSessionParticipant? participantByName(String name) =>
      _participants[name];

  FusionRoom? roomById(String id) => _rooms[id];

  String roomNameFor(String participantName) {
    final p = _participants[participantName];
    if (p == null) return '—';
    return _rooms[p.roomId]?.name ?? '—';
  }

  List<String> stageNamesIn(String roomId) {
    final room = _rooms[roomId];
    if (room == null) return const [];
    final names = room.stageParticipantIds
        .where((id) => _participants[id]?.roomId == roomId)
        .toList();
    return names;
  }

  String? primaryStageName(String roomId) {
    final room = _rooms[roomId];
    if (room == null) return null;
    final primary = room.primaryStageId;
    if (primary != null &&
        room.stageParticipantIds.contains(primary) &&
        _participants[primary]?.roomId == roomId) {
      return primary;
    }
    final stage = stageNamesIn(roomId);
    return stage.isEmpty ? null : stage.first;
  }

  /// Participant mis en avant pour l'UI (stage primaire ou premier de la room).
  String featuredNameInView() {
    final primary = primaryStageName(_viewingRoomId);
    if (primary != null) return primary;
    final people = participantsInRoom(_viewingRoomId);
    if (people.isEmpty) return localDisplayName;
    final remote = people.where((p) => !p.isLocal).toList();
    if (remote.isNotEmpty) return remote.first.displayName;
    return people.first.displayName;
  }

  bool isOnStage(String name, {String? roomId}) {
    final rid = roomId ?? _viewingRoomId;
    return _rooms[rid]?.stageParticipantIds.contains(name) == true;
  }

  bool get canManageParticipants =>
      FusionPermissions.canManageParticipants(localRole);
  bool get canManageStage => FusionPermissions.canManageStage(localRole);
  bool get canManageRooms => FusionPermissions.canManageRooms(localRole);
  bool get canRemoveFromFusion =>
      FusionPermissions.canRemoveFromFusion(localRole);
  bool get canMuteOthers => FusionPermissions.canMuteOthers(localRole);
  bool get canCreateActivities =>
      localRole == FusionRole.host || localRole == FusionRole.coHost;
  bool get canShare => localRole != FusionRole.audience;
  bool get canReact => localRole != FusionRole.audience;
  bool get canInteractActivities => localRole != FusionRole.audience;

  FusionCaptionServiceState get captionState => _captionState;
  FusionTranslationServiceState get translationState => _translationState;
  FusionCaptionDisplayMode get captionDisplayMode => _captionDisplayMode;
  String get preferredLanguageCode => _preferredLanguageCode;
  FusionLanguageOption get preferredLanguage =>
      FusionLanguageOption.byCode(_preferredLanguageCode);
  double get captionTextScale => _captionTextScale;
  bool get showSpeakerInCaptions => _showSpeakerInCaptions;
  FusionOmniPresenceState get omniPresence => _omniPresence;
  bool get omniEnabledForSession => _omniEnabledForSession;
  String? get currentTopic => _currentTopic;

  List<FusionCaptionLine> captionsInView({int limit = 40}) {
    final list = _captionsByRoom[_viewingRoomId] ?? const [];
    if (list.length <= limit) return List.unmodifiable(list);
    return List.unmodifiable(list.sublist(list.length - limit));
  }

  FusionCaptionLine? get latestCaption {
    final list = _captionsByRoom[_viewingRoomId];
    if (list == null || list.isEmpty) return null;
    return list.last;
  }

  List<FusionContextEvent> contextEventsInView({int limit = 30}) {
    final list = (_eventsByRoom[_viewingRoomId] ?? const [])
        .where((e) => !e.dismissed)
        .toList();
    if (list.length <= limit) return list;
    return list.sublist(list.length - limit);
  }

  FusionContextEvent? get latestContextCard {
    final list = contextEventsInView();
    for (var i = list.length - 1; i >= 0; i--) {
      final e = list[i];
      if (e.type != FusionContextEventType.speaker) return e;
    }
    return null;
  }

  bool get captionsActive =>
      _captionState == FusionCaptionServiceState.active ||
      _captionState == FusionCaptionServiceState.starting ||
      _captionState == FusionCaptionServiceState.reconnecting;

  bool get translationActive =>
      _translationState == FusionTranslationServiceState.translating ||
      _translationState == FusionTranslationServiceState.starting ||
      _translationState == FusionTranslationServiceState.reconnecting;


  FusionStageContent? get viewingSharedContent =>
      viewingRoom.sharedContent?.active == true
          ? viewingRoom.sharedContent
          : null;

  FusionActivity? get viewingActivity {
    final a = viewingRoom.activity;
    if (a == null || a.type == FusionActivityType.none) return null;
    if (a.lifecycle == FusionActivityLifecycle.closed ||
        a.lifecycle == FusionActivityLifecycle.ended) {
      return null;
    }
    return a;
  }

  /// Priorité Stage : activité occupante > contenu partagé > participant.
  FusionStageContentType stageModeInView() {
    final activity = viewingActivity;
    if (activity != null && activity.type.occupiesStage && activity.isActive) {
      if (activity.type == FusionActivityType.watch ||
          activity.type == FusionActivityType.listen) {
        return FusionStageContentType.video;
      }
      if (activity.type == FusionActivityType.poll ||
          activity.type == FusionActivityType.quiz) {
        return FusionStageContentType.document;
      }
    }
    final shared = viewingSharedContent;
    if (shared != null) return shared.type;
    return FusionStageContentType.participant;
  }

  // —— Stage ——

  bool addToStage(String name, {String? roomId}) {
    if (!canManageStage) return false;
    final rid = roomId ?? _viewingRoomId;
    final room = _rooms[rid];
    final p = _participants[name];
    if (room == null || p == null || p.roomId != rid) return false;
    room.stageParticipantIds.add(name);
    room.primaryStageId ??= name;
    notifyListeners();
    return true;
  }

  bool removeFromStage(String name, {String? roomId}) {
    if (!canManageStage) return false;
    final rid = roomId ?? _viewingRoomId;
    final room = _rooms[rid];
    if (room == null) return false;
    room.stageParticipantIds.remove(name);
    if (room.primaryStageId == name) {
      room.primaryStageId =
          room.stageParticipantIds.isEmpty ? null : room.stageParticipantIds.first;
    }
    notifyListeners();
    return true;
  }

  bool setPrimaryStage(String name, {String? roomId}) {
    if (!canManageStage) return false;
    final rid = roomId ?? _viewingRoomId;
    final room = _rooms[rid];
    final p = _participants[name];
    if (room == null || p == null || p.roomId != rid) return false;
    room.stageParticipantIds.add(name);
    room.primaryStageId = name;
    notifyListeners();
    return true;
  }

  /// Sélection locale de focus UI (participant peut se mettre en avant pour soi).
  bool focusOnStage(String name, {String? roomId}) {
    final rid = roomId ?? _viewingRoomId;
    final room = _rooms[rid];
    final p = _participants[name];
    if (room == null || p == null || p.roomId != rid) return false;
    room.stageParticipantIds.add(name);
    room.primaryStageId = name;
    notifyListeners();
    return true;
  }

  // —— Sharing ——

  bool shareContent({
    required FusionStageContentType type,
    String? title,
    String? subtitle,
  }) {
    if (!canShare) return false;
    if (type == FusionStageContentType.empty ||
        type == FusionStageContentType.participant) {
      return false;
    }
    _contentSeq += 1;
    viewingRoom.sharedContent = FusionStageContent(
      id: 'share_$_contentSeq',
      type: type,
      owner: localDisplayName,
      title: title ?? type.labelFr,
      subtitle: subtitle,
      active: true,
      previewSeed: _contentSeq * 17,
    );
    notifyListeners();
    return true;
  }

  bool stopSharing({String? roomId}) {
    final room = _rooms[roomId ?? _viewingRoomId];
    if (room == null || room.sharedContent == null) return false;
    if (room.sharedContent!.owner != localDisplayName && !canManageStage) {
      return false;
    }
    room.sharedContent = null;
    notifyListeners();
    return true;
  }

  // —— Activities ——

  bool startActivity(FusionActivity activity, {String? roomId}) {
    final room = _rooms[roomId ?? _viewingRoomId];
    if (room == null) return false;
    final needsHost = activity.type == FusionActivityType.watch ||
        activity.type == FusionActivityType.listen ||
        activity.type == FusionActivityType.poll ||
        activity.type == FusionActivityType.quiz ||
        activity.type == FusionActivityType.document ||
        activity.type == FusionActivityType.whiteboard;
    if (needsHost && !canCreateActivities) return false;
    if (!needsHost && !canInteractActivities) return false;
    activity.lifecycle = FusionActivityLifecycle.active;
    room.activity = activity;
    notifyListeners();
    return true;
  }

  FusionActivity? createWatchTogether({String title = 'Film Fusion'}) {
    if (!canCreateActivities) return null;
    _activitySeq += 1;
    final activity = FusionActivity(
      id: 'act_$_activitySeq',
      type: FusionActivityType.watch,
      createdBy: localDisplayName,
      title: title,
      media: FusionMediaData(title: title, durationSeconds: 240),
    );
    return startActivity(activity) ? activity : null;
  }

  FusionActivity? createListenTogether({
    String title = 'Playlist Fusion',
    String artist = 'FUNET Radio',
  }) {
    if (!canCreateActivities) return null;
    _activitySeq += 1;
    final activity = FusionActivity(
      id: 'act_$_activitySeq',
      type: FusionActivityType.listen,
      createdBy: localDisplayName,
      title: title,
      media: FusionMediaData(
        title: title,
        artist: artist,
        durationSeconds: 210,
      ),
    );
    return startActivity(activity) ? activity : null;
  }

  FusionActivity? createPoll({
    required String question,
    required List<String> options,
    bool multiSelect = false,
  }) {
    if (!canCreateActivities) return null;
    final opts = options.where((o) => o.trim().isNotEmpty).toList();
    if (question.trim().isEmpty || opts.length < 2) return null;
    _activitySeq += 1;
    final activity = FusionActivity(
      id: 'act_$_activitySeq',
      type: FusionActivityType.poll,
      createdBy: localDisplayName,
      title: question.trim(),
      poll: FusionPollData(
        question: question.trim(),
        options: [
          for (var i = 0; i < opts.length; i++)
            FusionPollOption(id: 'opt_$i', label: opts[i].trim()),
        ],
        multiSelect: multiSelect,
      ),
    );
    return startActivity(activity) ? activity : null;
  }

  FusionActivity? createQuiz({
    required String question,
    required List<String> options,
    required int correctIndex,
  }) {
    if (!canCreateActivities) return null;
    final opts = options.where((o) => o.trim().isNotEmpty).toList();
    if (question.trim().isEmpty ||
        opts.length < 2 ||
        correctIndex < 0 ||
        correctIndex >= opts.length) {
      return null;
    }
    _activitySeq += 1;
    final activity = FusionActivity(
      id: 'act_$_activitySeq',
      type: FusionActivityType.quiz,
      createdBy: localDisplayName,
      title: question.trim(),
      quiz: FusionQuizData(
        question: question.trim(),
        options: opts.map((e) => e.trim()).toList(),
        correctIndex: correctIndex,
      ),
    );
    return startActivity(activity) ? activity : null;
  }

  FusionActivity? openCollaboration(FusionActivityType type, {String? title}) {
    if (type != FusionActivityType.notes &&
        type != FusionActivityType.document &&
        type != FusionActivityType.tasks &&
        type != FusionActivityType.whiteboard) {
      return null;
    }
    if ((type == FusionActivityType.document ||
            type == FusionActivityType.whiteboard) &&
        !canCreateActivities) {
      return null;
    }
    if (!canInteractActivities) return null;
    _activitySeq += 1;
    final activity = FusionActivity(
      id: 'act_$_activitySeq',
      type: type,
      createdBy: localDisplayName,
      title: title ?? type.labelFr,
      notes: type == FusionActivityType.notes
          ? FusionNotesData(title: title ?? 'Notes Fusion')
          : null,
      document: type == FusionActivityType.document
          ? FusionDocumentData(
              title: title ?? 'Document Fusion',
              owner: localDisplayName,
            )
          : null,
      tasks: type == FusionActivityType.tasks ? FusionTasksData() : null,
    );
    return startActivity(activity) ? activity : null;
  }

  bool stopActivity({String? roomId}) {
    final room = _rooms[roomId ?? _viewingRoomId];
    final activity = room?.activity;
    if (room == null || activity == null) return false;
    if (activity.createdBy != localDisplayName && !canCreateActivities) {
      return false;
    }
    activity.lifecycle = FusionActivityLifecycle.closed;
    room.activity = null;
    notifyListeners();
    return true;
  }

  bool pauseActivity({String? roomId}) {
    final activity = _rooms[roomId ?? _viewingRoomId]?.activity;
    if (activity == null || !activity.isActive) return false;
    activity.lifecycle = FusionActivityLifecycle.paused;
    final media = activity.media;
    if (media != null && media.playState == FusionMediaPlayState.playing) {
      media.playState = FusionMediaPlayState.paused;
    }
    notifyListeners();
    return true;
  }

  bool resumeActivity({String? roomId}) {
    final activity = _rooms[roomId ?? _viewingRoomId]?.activity;
    if (activity == null) return false;
    activity.lifecycle = FusionActivityLifecycle.active;
    notifyListeners();
    return true;
  }

  bool setMediaPlayState(FusionMediaPlayState state, {String? roomId}) {
    final activity = _rooms[roomId ?? _viewingRoomId]?.activity;
    final media = activity?.media;
    if (media == null || !canInteractActivities) return false;
    media.playState = state;
    if (state == FusionMediaPlayState.stopped ||
        state == FusionMediaPlayState.ended) {
      media.progressSeconds = 0;
    }
    if (state == FusionMediaPlayState.playing) {
      activity!.lifecycle = FusionActivityLifecycle.active;
    } else if (state == FusionMediaPlayState.paused) {
      activity!.lifecycle = FusionActivityLifecycle.paused;
    }
    notifyListeners();
    return true;
  }

  bool seekMedia(int seconds, {String? roomId}) {
    final media = _rooms[roomId ?? _viewingRoomId]?.activity?.media;
    if (media == null || !canInteractActivities) return false;
    media.progressSeconds = seconds.clamp(0, media.durationSeconds);
    notifyListeners();
    return true;
  }

  bool votePoll(String optionId, {String? roomId}) {
    if (!canInteractActivities) return false;
    final poll = _rooms[roomId ?? _viewingRoomId]?.activity?.poll;
    if (poll == null || poll.closed) return false;
    if (!poll.multiSelect) {
      for (final o in poll.options) {
        o.voterIds.remove(localDisplayName);
      }
    }
    FusionPollOption? option;
    for (final o in poll.options) {
      if (o.id == optionId) {
        option = o;
        break;
      }
    }
    if (option == null) return false;
    if (option.voterIds.contains(localDisplayName) && poll.multiSelect) {
      option.voterIds.remove(localDisplayName);
    } else {
      option.voterIds.add(localDisplayName);
    }
    notifyListeners();
    return true;
  }

  bool closePoll({String? roomId}) {
    final poll = _rooms[roomId ?? _viewingRoomId]?.activity?.poll;
    if (poll == null || !canCreateActivities) return false;
    poll.closed = true;
    notifyListeners();
    return true;
  }

  bool answerQuiz(int optionIndex, {String? roomId}) {
    if (!canInteractActivities) return false;
    final quiz = _rooms[roomId ?? _viewingRoomId]?.activity?.quiz;
    if (quiz == null || quiz.revealed) return false;
    if (optionIndex < 0 || optionIndex >= quiz.options.length) return false;
    quiz.answers[localDisplayName] = optionIndex;
    notifyListeners();
    return true;
  }

  bool revealQuiz({String? roomId}) {
    final quiz = _rooms[roomId ?? _viewingRoomId]?.activity?.quiz;
    if (quiz == null || !canCreateActivities) return false;
    quiz.revealed = true;
    notifyListeners();
    return true;
  }

  bool updateNotes({String? title, String? body, String? roomId}) {
    final notes = _rooms[roomId ?? _viewingRoomId]?.activity?.notes;
    if (notes == null || !canInteractActivities) return false;
    if (title != null) notes.title = title;
    if (body != null) notes.body = body;
    notifyListeners();
    return true;
  }

  bool createTask(String title, {String? assignee, String? roomId}) {
    final tasks = _rooms[roomId ?? _viewingRoomId]?.activity?.tasks;
    if (tasks == null || !canInteractActivities) return false;
    final t = title.trim();
    if (t.isEmpty) return false;
    _taskSeq += 1;
    tasks.items.add(
      FusionTaskItem(
        id: 'task_$_taskSeq',
        title: t,
        assignee: assignee,
      ),
    );
    notifyListeners();
    return true;
  }

  bool setTaskStatus(String taskId, FusionTaskStatus status, {String? roomId}) {
    final tasks = _rooms[roomId ?? _viewingRoomId]?.activity?.tasks;
    if (tasks == null || !canInteractActivities) return false;
    FusionTaskItem? item;
    for (final t in tasks.items) {
      if (t.id == taskId) {
        item = t;
        break;
      }
    }
    if (item == null) return false;
    item.status = status;
    notifyListeners();
    return true;
  }

  // —— Communication intelligence (UI / simulation) ——

  @override
  void dispose() {
    _captionSimTimer?.cancel();
    super.dispose();
  }

  bool setCaptionsEnabled(bool enabled) {
    if (enabled) {
      _captionState = FusionCaptionServiceState.starting;
      notifyListeners();
      _captionSimTimer?.cancel();
      _captionSimTimer = Timer(const Duration(milliseconds: 600), () {
        _captionState = FusionCaptionServiceState.active;
        if (_omniEnabledForSession) {
          _omniPresence = FusionOmniPresenceState.listening;
        }
        _pushSimulatedCaption();
        _startCaptionSimulation();
        notifyListeners();
      });
    } else {
      _captionSimTimer?.cancel();
      _captionState = FusionCaptionServiceState.off;
      if (_translationState == FusionTranslationServiceState.off &&
          _omniEnabledForSession) {
        _omniPresence = FusionOmniPresenceState.available;
      }
      notifyListeners();
    }
    return true;
  }

  bool setCaptionServiceState(FusionCaptionServiceState state) {
    _captionState = state;
    if (state == FusionCaptionServiceState.active) {
      _startCaptionSimulation();
    } else {
      _captionSimTimer?.cancel();
    }
    notifyListeners();
    return true;
  }

  bool setTranslationEnabled(bool enabled) {
    if (enabled) {
      _translationState = FusionTranslationServiceState.starting;
      notifyListeners();
      Timer(const Duration(milliseconds: 500), () {
        _translationState = FusionTranslationServiceState.translating;
        if (_captionDisplayMode == FusionCaptionDisplayMode.original) {
          _captionDisplayMode = FusionCaptionDisplayMode.translated;
        }
        _retranslateCaptionsInView();
        if (_omniEnabledForSession) {
          _omniPresence = FusionOmniPresenceState.analyzing;
        }
        notifyListeners();
      });
    } else {
      _translationState = FusionTranslationServiceState.off;
      if (_captionDisplayMode != FusionCaptionDisplayMode.original) {
        _captionDisplayMode = FusionCaptionDisplayMode.original;
      }
      notifyListeners();
    }
    return true;
  }

  bool setTranslationServiceState(FusionTranslationServiceState state) {
    _translationState = state;
    notifyListeners();
    return true;
  }

  bool setPreferredLanguage(String code) {
    _preferredLanguageCode = FusionLanguageOption.byCode(code).code;
    _retranslateCaptionsInView();
    notifyListeners();
    return true;
  }

  bool setCaptionDisplayMode(FusionCaptionDisplayMode mode) {
    _captionDisplayMode = mode;
    notifyListeners();
    return true;
  }

  bool setCaptionTextScale(double scale) {
    _captionTextScale = scale.clamp(0.9, 1.4);
    notifyListeners();
    return true;
  }

  bool setShowSpeakerInCaptions(bool value) {
    _showSpeakerInCaptions = value;
    notifyListeners();
    return true;
  }

  bool clearCaptionsInView() {
    _captionsByRoom[_viewingRoomId] = [];
    notifyListeners();
    return true;
  }

  bool setOmniEnabledForSession(bool enabled) {
    _omniEnabledForSession = enabled;
    _omniPresence = enabled
        ? FusionOmniPresenceState.available
        : FusionOmniPresenceState.inactive;
    notifyListeners();
    return true;
  }

  bool setOmniPresence(FusionOmniPresenceState state) {
    if (!_omniEnabledForSession &&
        state != FusionOmniPresenceState.inactive) {
      return false;
    }
    _omniPresence = state;
    notifyListeners();
    return true;
  }

  bool dismissContextEvent(String id) {
    final list = _eventsByRoom[_viewingRoomId];
    if (list == null) return false;
    for (final e in list) {
      if (e.id == id) {
        e.dismissed = true;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  /// Injection UI / tests d'un événement déjà interprété (pas de NLP local).
  bool pushContextEvent(FusionContextEvent event) {
    final list = _eventsByRoom.putIfAbsent(event.roomId, () => []);
    list.add(event);
    while (list.length > _maxContextEvents) {
      list.removeAt(0);
    }
    if (event.type == FusionContextEventType.topic) {
      _currentTopic = event.title;
    }
    if (_omniEnabledForSession) {
      _omniPresence = FusionOmniPresenceState.analyzing;
    }
    notifyListeners();
    return true;
  }

  void _startCaptionSimulation() {
    _captionSimTimer?.cancel();
    _captionSimTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_captionState != FusionCaptionServiceState.active) return;
      _pushSimulatedCaption();
      notifyListeners();
    });
  }

  void _pushSimulatedCaption() {
    final people = participantsInRoom(_viewingRoomId);
    if (people.isEmpty) return;
    final speaker = people[_captionSeq % people.length].displayName;
    final original = _simLines[_captionSeq % _simLines.length];
    _captionSeq += 1;
    final line = FusionCaptionLine(
      id: 'cap_$_captionSeq',
      roomId: _viewingRoomId,
      speaker: speaker,
      originalText: original,
      detectedLanguage: 'fr',
      at: DateTime.now(),
      translatedText: translationActive
          ? _mockTranslate(original, _preferredLanguageCode)
          : null,
    );
    final list = _captionsByRoom.putIfAbsent(_viewingRoomId, () => []);
    list.add(line);
    while (list.length > _maxCaptionLines) {
      list.removeAt(0);
    }
    _maybeEmitContextFromLine(line);
  }

  void _retranslateCaptionsInView() {
    final list = _captionsByRoom[_viewingRoomId];
    if (list == null) return;
    for (final line in list) {
      line.translatedText = translationActive
          ? _mockTranslate(line.originalText, _preferredLanguageCode)
          : null;
    }
  }

  String _mockTranslate(String source, String targetCode) {
    // Simulation UI uniquement — utilise le contrat surface fusionCaption.
    // Aucun moteur STT/Translator réel.
    if (targetCode == 'fr') return source;
    final tag = targetCode.split('-').first;
    return '[$tag] $source';
  }

  void _maybeEmitContextFromLine(FusionCaptionLine line) {
    if (!_omniEnabledForSession) return;
    final t = line.originalText.toLowerCase();
    FusionContextEventType? type;
    String? title;
    String? detail = line.originalText;
    if (t.contains('question') || t.contains('?')) {
      type = FusionContextEventType.question;
      title = 'OMNI a détecté une question';
    } else if (t.contains('tâche') || t.contains('préparer')) {
      type = FusionContextEventType.task;
      title = 'OMNI a détecté une tâche';
      detail = 'Préparer la maquette — ${line.speaker}';
    } else if (t.contains('vendredi') ||
        t.contains('lundi') ||
        t.contains('date')) {
      type = FusionContextEventType.date;
      title = 'OMNI a détecté une date';
    } else if (t.contains('décision') || t.contains('décidé')) {
      type = FusionContextEventType.decision;
      title = 'OMNI a détecté une décision';
    } else if (t.contains('sujet') || t.contains('campagne')) {
      type = FusionContextEventType.topic;
      title = 'Sujet actuel : Design de la nouvelle campagne';
      detail = null;
    }
    if (type == null) return;
    pushContextEvent(
      FusionContextEvent(
        id: 'ctx_${++_contextSeq}',
        roomId: _viewingRoomId,
        type: type,
        title: title!,
        detail: detail,
        speaker: line.speaker,
        at: DateTime.now(),
      ),
    );
  }

  // —— Rooms ——

  FusionRoom? createBreakoutRoom({
    required String name,
    int? capacity,
  }) {
    if (!canManageRooms) return null;
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    _breakoutSeq += 1;
    final id = 'breakout_$_breakoutSeq';
    final room = FusionRoom(
      id: id,
      name: trimmed,
      isMain: false,
      capacity: capacity,
      createdBy: localDisplayName,
    );
    _rooms[id] = room;
    notifyListeners();
    return room;
  }

  bool renameBreakoutRoom(String roomId, String name) {
    if (!canManageRooms) return false;
    final room = _rooms[roomId];
    if (room == null || room.isMain || room.closed) return false;
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;
    room.name = trimmed;
    notifyListeners();
    return true;
  }

  /// Ferme la breakout et ramène tous ses participants en Main Room.
  bool closeBreakoutRoom(String roomId) {
    if (!canManageRooms) return false;
    final room = _rooms[roomId];
    if (room == null || room.isMain || room.closed) return false;

    final toMove = participantsInRoom(roomId).map((p) => p.displayName).toList();
    for (final name in toMove) {
      _assignRoomInternal(name, FusionRoom.mainId);
    }
    room.stageParticipantIds.clear();
    room.primaryStageId = null;
    room.sharedContent = null;
    room.activity = null;
    room.closed = true;
    _rooms.remove(roomId);

    if (_viewingRoomId == roomId) {
      _viewingRoomId = FusionRoom.mainId;
    }
    notifyListeners();
    return true;
  }

  bool moveParticipant(String name, String toRoomId) {
    if (!canManageRooms && !canManageParticipants) return false;
    final room = _rooms[toRoomId];
    if (room == null || room.closed) return false;
    if (room.capacity != null &&
        countInRoom(toRoomId) >= room.capacity! &&
        _participants[name]?.roomId != toRoomId) {
      return false;
    }
    final ok = _assignRoomInternal(name, toRoomId);
    if (ok) notifyListeners();
    return ok;
  }

  /// L'utilisateur local rejoint une room (ne quitte pas la Fusion).
  bool joinRoom(String roomId) {
    if (!FusionPermissions.canJoinBreakout(localRole) &&
        roomId != FusionRoom.mainId) {
      return false;
    }
    final room = _rooms[roomId];
    if (room == null || room.closed) return false;
    if (room.capacity != null &&
        countInRoom(roomId) >= room.capacity! &&
        localParticipant?.roomId != roomId) {
      return false;
    }
    final ok = _assignRoomInternal(localDisplayName, roomId);
    if (ok) {
      _viewingRoomId = roomId;
      notifyListeners();
    }
    return ok;
  }

  bool leaveBreakoutToMain() {
    final ok = _assignRoomInternal(localDisplayName, FusionRoom.mainId);
    if (ok) {
      _viewingRoomId = FusionRoom.mainId;
      notifyListeners();
    }
    return ok;
  }

  /// Affiche une room sans forcément y déplacer le local (host preview).
  bool viewRoom(String roomId) {
    final room = _rooms[roomId];
    if (room == null || room.closed) return false;
    // Host/co-host peuvent prévisualiser ; sinon seulement sa propre room.
    if (!canManageRooms && localParticipant?.roomId != roomId) {
      return false;
    }
    _viewingRoomId = roomId;
    notifyListeners();
    return true;
  }

  // —— Participants ——

  bool setMicMuted(String name, bool muted) {
    final p = _participants[name];
    if (p == null) return false;
    if (p.isLocal || canMuteOthers) {
      p.micMuted = muted;
      notifyListeners();
      return true;
    }
    return false;
  }

  bool setCamOff(String name, bool off) {
    final p = _participants[name];
    if (p == null) return false;
    if (p.isLocal || canManageParticipants) {
      p.camOff = off;
      notifyListeners();
      return true;
    }
    return false;
  }

  bool toggleLocalMic() {
    final p = localParticipant;
    if (p == null) return false;
    p.micMuted = !p.micMuted;
    notifyListeners();
    return true;
  }

  bool toggleLocalCam() {
    final p = localParticipant;
    if (p == null) return false;
    p.camOff = !p.camOff;
    notifyListeners();
    return true;
  }

  bool removeFromFusion(String name) {
    if (!canRemoveFromFusion) return false;
    if (name == localDisplayName) return false;
    final p = _participants.remove(name);
    if (p == null) return false;
    for (final room in _rooms.values) {
      room.stageParticipantIds.remove(name);
      if (room.primaryStageId == name) {
        room.primaryStageId = room.stageParticipantIds.isEmpty
            ? null
            : room.stageParticipantIds.first;
      }
    }
    notifyListeners();
    return true;
  }

  bool setRole(String name, FusionRole role) {
    if (!canRemoveFromFusion) return false; // host only
    final p = _participants[name];
    if (p == null) return false;
    if (role == FusionRole.host) {
      // Un seul host : rétrograder l'ancien.
      for (final other in _participants.values) {
        if (other.role == FusionRole.host && other.displayName != name) {
          other.role = FusionRole.coHost;
        }
      }
    }
    p.role = role;
    notifyListeners();
    return true;
  }

  bool addParticipants(Iterable<String> names) {
    var changed = false;
    for (final raw in names) {
      final name = raw.trim();
      if (name.isEmpty || _participants.containsKey(name)) continue;
      _participants[name] = FusionSessionParticipant(
        id: name,
        displayName: name,
        role: FusionRole.participant,
        roomId: FusionRoom.mainId,
      );
      changed = true;
    }
    if (changed) notifyListeners();
    return changed;
  }

  /// Répartition automatique équilibrée (simulée) vers les breakouts ouvertes.
  bool autoAssignToBreakouts() {
    if (!canManageRooms) return false;
    final rooms = breakoutRooms;
    if (rooms.isEmpty) return false;
    final candidates = _participants.values
        .where((p) =>
            !p.isLocal &&
            p.role != FusionRole.host &&
            p.roomId == FusionRoom.mainId)
        .toList();
    if (candidates.isEmpty) return false;
    var i = 0;
    for (final p in candidates) {
      final room = rooms[i % rooms.length];
      if (room.capacity != null && countInRoom(room.id) >= room.capacity!) {
        i++;
        continue;
      }
      _assignRoomInternal(p.displayName, room.id);
      i++;
    }
    notifyListeners();
    return true;
  }

  // —— Internals ——

  bool _assignRoomInternal(String name, String toRoomId) {
    final p = _participants[name];
    final toRoom = _rooms[toRoomId];
    if (p == null || toRoom == null || toRoom.closed) return false;
    if (p.roomId == toRoomId) return true;

    final fromRoom = _rooms[p.roomId];
    if (fromRoom != null) {
      fromRoom.stageParticipantIds.remove(name);
      if (fromRoom.primaryStageId == name) {
        fromRoom.primaryStageId = fromRoom.stageParticipantIds.isEmpty
            ? null
            : fromRoom.stageParticipantIds.first;
      }
    }
    p.roomId = toRoomId;
    return true;
  }

  void _seedStageForRoom(String roomId) {
    final room = _rooms[roomId];
    if (room == null) return;
    final people = participantsInRoom(roomId);
    if (people.isEmpty) return;
    final featured = people.length > 1
        ? people.firstWhere((p) => !p.isLocal, orElse: () => people.first)
        : people.first;
    room.stageParticipantIds
      ..clear()
      ..add(featured.displayName);
    room.primaryStageId = featured.displayName;
  }
}
