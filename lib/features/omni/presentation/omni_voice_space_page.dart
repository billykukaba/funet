import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:funet/core/omni/context_engine.dart';
import 'package:funet/core/omni/funet_call_link.dart';
import 'package:funet/core/omni/funet_call_link_factory.dart';
import 'package:funet/core/omni/funet_device_camera.dart';
import 'package:funet/core/omni/funet_device_camera_factory.dart';
import 'package:funet/core/omni/funet_device_turn.dart';
import 'package:funet/core/omni/omni_api_client.dart';
import 'package:funet/core/omni/omni_speech_clock.dart';
import 'package:funet/core/voice/speech_to_text_service.dart';
import 'package:funet/core/omni/widgets/omni_face_avatar.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/voice/background_voice_service.dart';

/// Full-screen Omni vocal conversation space.
class OmniVoiceSpacePage extends StatefulWidget {
  const OmniVoiceSpacePage({super.key, this.deviceSpeech});

  /// Injected in tests. Production uses the device speech_to_text engine.
  final SpeechToTextService? deviceSpeech;

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const OmniVoiceSpacePage(),
      ),
    );
  }

  @override
  State<OmniVoiceSpacePage> createState() => _OmniVoiceSpacePageState();
}

class _OmniVoiceSpacePageState extends State<OmniVoiceSpacePage> {
  static const _callUser = 'local-user';
  final AudioPlayer _callPlayer = AudioPlayer();
  final OmniSpeechClock _clock = OmniSpeechClock();
  final OmniApiClient _calls = const OmniApiClient();
  late final SpeechToTextService _speech;
  final FunetDeviceCamera _camera = createFunetDeviceCamera();
  late final FunetCallLink _callLink;
  Uint8List? _preview;
  Timer? _previewTimer;
  int _listenToken = 0;
  StreamSubscription<Duration>? _positions;
  StreamSubscription<void>? _completed;
  String? _callNote;
  String _callState = '';
  String _cameraState = '';
  int _playToken = 0;

  @override
  void initState() {
    super.initState();
    _speech = widget.deviceSpeech ?? SpeechToTextService();
    _callLink = createFunetCallLink(_calls);
    ContextEngine.instance.updateContext(currentScreen: 'omni');
    BackgroundVoiceService.instance.voiceState.setCurrentScreen('omni');
    _positions = _callPlayer.onPositionChanged.listen((position) {
      _clock.onPosition(position, token: _playToken);
      if (!mounted || !_clock.playing || _callState == 'speaking') return;
      setState(() => _callState = 'speaking');
    });
    _completed = _callPlayer.onPlayerComplete.listen((_) {
      _clock.onCompleted(token: _playToken);
      if (!mounted || _callState == 'interrupted') return;
      setState(() => _callState = 'idle');
    });
  }

  @override
  void dispose() {
    final tab = FunetRootScope.maybeOf(context)?.currentIndex ?? 0;
    final screen = ContextEngine.screenForTab(tab);
    ContextEngine.instance.updateContext(
      currentScreen: screen,
      currentTabIndex: tab,
    );
    BackgroundVoiceService.instance.voiceState.setCurrentScreen(screen);
    _listenToken++;
    _previewTimer?.cancel();
    unawaited(_speech.stop());
    unawaited(_camera.stop());
    unawaited(_callLink.close());
    _positions?.cancel();
    _completed?.cancel();
    _clock.dispose();
    _callPlayer.dispose();
    unawaited(_calls.endCall(userId: _callUser));
    super.dispose();
  }

  Future<void> _refreshPreview(int token) async {
    if (!mounted || token != _listenToken) return;
    final shot = await _camera.capture();
    if (!mounted || token != _listenToken || !shot.opened) return;
    setState(() {
      _preview = shot.bytes;
      _cameraState = 'live';
    });
  }

  Future<void> _startCall(String kind) async {
    final token = ++_listenToken;
    _clock.interrupt();
    _playToken = _clock.token;
    try {
      await _callPlayer.stop();
      await _speech.stop();
      await _camera.stop();
    } catch (_) {}
    if (!mounted || token != _listenToken) return;
    Uint8List? frame;
    _previewTimer?.cancel();
    if (kind == 'video') {
      setState(() {
        _cameraState = 'opening';
        _callNote = 'Ouverture de la caméra de cet appareil.';
      });
      final shot = await _camera.capture();
      if (!mounted || token != _listenToken) return;
      if (!shot.opened) {
        await _camera.stop();
        setState(() {
          _preview = null;
          _cameraState = shot.fault == 'denied' ? 'denied' : 'absent';
          _callState = 'error';
          _callNote = shot.fault == 'denied' ? 'Caméra refusée.' : 'Caméra absente sur cet appareil.';
        });
        return;
      }
      frame = shot.bytes;
      setState(() {
        _preview = frame;
        _cameraState = 'live';
      });
      _previewTimer = Timer.periodic(const Duration(milliseconds: 700), (_) {
        unawaited(_refreshPreview(token));
      });
    }
    setState(() {
      _callNote = 'Parlez dans le micro de cet appareil.';
      _callState = 'listening';
    });
    final heard = await _speech.listenForUtterance(
      localeId: 'fr_FR',
      shouldContinue: () => mounted && token == _listenToken,
    );
    _previewTimer?.cancel();
    _previewTimer = null;
    if (kind == 'video') {
      final last = await _camera.capture();
      await _camera.stop();
      if (last.opened) frame = last.bytes;
      if (mounted) {
        setState(() {
          _preview = frame;
          _cameraState = 'stopped';
        });
      }
    }
    if (!mounted || token != _listenToken) return;
    final capture = classifyCapture(heard);
    if (capture == FunetCapture.cancelled) {
      setState(() {
        _callState = 'interrupted';
        _callNote = 'Micro arrêté.';
        if (kind == 'video') _cameraState = 'stopped';
      });
      return;
    }
    final deviceWav = heard.capturedWav;
    final hasWav = deviceWav != null && deviceWav.length >= 44;
    if (capture != FunetCapture.ready && !hasWav && frame == null) {
      setState(() {
        _callState = capture == FunetCapture.empty ? 'idle' : 'error';
        _callNote = switch (capture) {
          FunetCapture.denied => 'Micro refusé.',
          FunetCapture.absent => 'Microphone absent.',
          FunetCapture.empty => 'Aucune parole reconnue.',
          _ => 'Capture impossible.',
        };
      });
      return;
    }
    final spoken = heard.hasText ? heard.text!.trim() : '';
    final request = FunetDeviceTurn(text: spoken, kind: kind);
    setState(() {
      _callState = 'thinking';
      _callNote = spoken.isEmpty ? 'Image de la caméra de cet appareil.' : spoken;
    });
    final turn = await _calls.callTurn(
      userId: _callUser,
      kind: kind,
      listen: request.opensServerMicrophone,
      watch: false,
      text: request.text,
      source: spoken.isEmpty && frame != null ? 'funet_camera' : 'funet_microphone',
      image: frame,
      deviceAudio: deviceWav,
    );
    if (!mounted) return;
    if (!turn.reachable) {
      setState(() {
        _callState = 'offline';
        _callNote = turn.message;
      });
      return;
    }
    final wav = turn.wav;
    if (wav == null || wav.isEmpty) {
      setState(() {
        _callState = 'error';
        _callNote = turn.message.isEmpty ? 'Audio indisponible.' : turn.message;
      });
      return;
    }
    _clock.arm(turn.cues, duration: turn.duration);
    _playToken = _clock.token;
    setState(() {
      _callNote = turn.message.isEmpty ? 'Aucune parole reconnue.' : turn.message;
      _callState = 'thinking';
    });
    try {
      await _callPlayer.stop();
      await _callPlayer.play(BytesSource(wav));
    } catch (_) {
      _clock.interrupt();
      if (!mounted) return;
      setState(() => _callState = 'error');
    }
  }

  Future<void> _stopCall() async {
    _listenToken++;
    _previewTimer?.cancel();
    _previewTimer = null;
    _clock.interrupt();
    _playToken = _clock.token;
    try {
      await _speech.stop();
      await _camera.stop();
      await _callPlayer.stop();
      await _callLink.close();
    } catch (_) {}
    _preview = null;
    await _calls.endCall(userId: _callUser);
    if (!mounted) return;
    setState(() {
      _callState = 'interrupted';
      _callNote = 'Appel terminé.';
      _cameraState = '';
    });
  }

  Future<void> _openWebRtcLink() async {
    setState(() {
      _callState = 'thinking';
      _callNote = 'Préparation du lien WebRTC…';
    });
    final status = await _callLink.open(userId: _callUser, sessionId: 'a5-link');
    if (!mounted) return;
    final media = await _calls.callMediaStatus();
    if (!mounted) return;
    setState(() {
      _callState = status.connected ? 'speaking' : (status.available ? 'idle' : 'error');
      _callNote = [
        status.detail.isEmpty ? 'État WebRTC : ${status.state}' : status.detail,
        if (!media.webrtcMedia) 'Transport média entre deux appareils : non validé.',
        if (!media.turnConfigured) 'TURN : non configuré.',
        'STUN : ${media.stun}',
      ].join(' ');
    });
  }

  @override
  Widget build(BuildContext context) {
    final voiceState = BackgroundVoiceService.instance.voiceState;

    return Scaffold(
      backgroundColor: FunetColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Omni'),
        leading: IconButton(
          icon: const FunetIcon(FunetSymbols.close),
          onPressed: () {
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
        actions: [
          ListenableBuilder(
            listenable: voiceState,
            builder: (context, _) {
              return IconButton(
                tooltip: voiceState.userPausedListening
                    ? 'Reprendre l\'écoute'
                    : 'Mettre en pause',
                onPressed: () => BackgroundVoiceService.instance
                    .toggleListening(context),
                icon: FunetIcon(
                  voiceState.isOmniMicActive || voiceState.isOmniListening
                      ? FunetSymbols.mic
                      : FunetSymbols.micOff,
                  color: voiceState.isOmniMicActive ||
                          voiceState.isOmniListening
                      ? FunetColors.gold
                      : Colors.white54,
                ),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: voiceState,
        builder: (context, _) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Spacer(),
                  if (_preview != null || _cameraState.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        children: [
                          if (_preview != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.memory(
                                _preview!,
                                width: 160,
                                height: 120,
                                fit: BoxFit.cover,
                                gaplessPlayback: true,
                              ),
                            ),
                          if (_cameraState.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                'Caméra : $_cameraState',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.white54,
                                    ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  OmniFaceAvatar(
                    size: 120,
                    active: voiceState.isOmniMicActive ||
                        voiceState.isOmniProcessing ||
                        voiceState.isOmniSpeaking,
                    showLabels: true,
                    listening: voiceState.isOmniListening ||
                        voiceState.isOmniMicActive,
                    thinking: voiceState.isOmniProcessing,
                    speaking: voiceState.isOmniSpeaking || _callState == 'speaking',
                    confirming: voiceState.pendingProposal != null,
                    speechText: voiceState.speechText,
                    speechClock: _clock,
                    callState: _callState,
                  ),
                  const SizedBox(height: 28),
                  Text(
                    voiceState.isOmniSpeaking
                        ? 'Omni répond…'
                        : voiceState.isOmniProcessing
                            ? 'Omni réfléchit…'
                            : voiceState.isOmniMicActive
                                ? 'Je t\'écoute'
                                : voiceState.userPausedListening
                                    ? 'Micro en pause'
                                    : 'Initialisation du micro…',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: FunetColors.goldSoft,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Parle naturellement. Omni n\'agit que sur demande claire.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white60,
                        ),
                  ),
                  const SizedBox(height: 16),
                  if (_callNote != null)
                    Text(
                      _callNote!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: () => _startCall('audio'),
                        child: const Text('Appel audio'),
                      ),
                      OutlinedButton(
                        onPressed: () => _startCall('video'),
                        child: const Text('Appel vidéo'),
                      ),
                      OutlinedButton(
                        onPressed: _openWebRtcLink,
                        child: const Text('Lien WebRTC'),
                      ),
                      OutlinedButton(
                        onPressed: _stopCall,
                        child: const Text('Terminer'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (voiceState.lastRecognizedText.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Text(
                        voiceState.lastRecognizedText,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  const Spacer(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
