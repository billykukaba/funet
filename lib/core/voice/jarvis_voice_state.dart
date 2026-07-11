import 'package:flutter/foundation.dart';
import 'package:funet/core/voice/jarvis_voice_session_phase.dart';

/// Observable state for continuous Jarvis voice mode.
class JarvisVoiceState extends ChangeNotifier {
  bool isJarvisListening = false;
  bool isJarvisProcessing = false;
  bool isJarvisSpeaking = false;
  bool isJarvisMicReady = false;
  bool userPausedListening = false;
  JarvisVoiceSessionPhase sessionPhase = JarvisVoiceSessionPhase.idle;
  String lastRecognizedText = '';
  String currentScreen = 'home';
  Map<String, dynamic>? pendingProposal;

  /// Mic appears available to the user (ready, not paused, not speaking).
  bool get isJarvisMicActive =>
      isJarvisMicReady &&
      !userPausedListening &&
      sessionPhase != JarvisVoiceSessionPhase.speaking;

  void setSessionPhase(JarvisVoiceSessionPhase phase) {
    if (sessionPhase == phase) return;
    sessionPhase = phase;
    isJarvisListening = phase == JarvisVoiceSessionPhase.listening ||
        phase == JarvisVoiceSessionPhase.restarting;
    notifyListeners();
  }

  void setListening(bool value) {
    if (value) {
      setSessionPhase(JarvisVoiceSessionPhase.listening);
    } else if (sessionPhase == JarvisVoiceSessionPhase.listening ||
        sessionPhase == JarvisVoiceSessionPhase.restarting) {
      setSessionPhase(JarvisVoiceSessionPhase.idle);
    }
  }

  void setProcessing(bool value) {
    if (isJarvisProcessing == value) return;
    isJarvisProcessing = value;
    if (value) {
      setSessionPhase(JarvisVoiceSessionPhase.processing);
    } else if (sessionPhase == JarvisVoiceSessionPhase.processing) {
      setSessionPhase(JarvisVoiceSessionPhase.idle);
    }
    notifyListeners();
  }

  void setSpeaking(bool value) {
    if (isJarvisSpeaking == value) return;
    isJarvisSpeaking = value;
    if (value) {
      setSessionPhase(JarvisVoiceSessionPhase.speaking);
    } else if (sessionPhase == JarvisVoiceSessionPhase.speaking) {
      setSessionPhase(JarvisVoiceSessionPhase.idle);
    }
    notifyListeners();
  }

  void setMicReady(bool value) {
    if (isJarvisMicReady == value) return;
    isJarvisMicReady = value;
    notifyListeners();
  }

  void setUserPaused(bool value) {
    if (userPausedListening == value) return;
    userPausedListening = value;
    if (value) {
      setSessionPhase(JarvisVoiceSessionPhase.idle);
    }
    notifyListeners();
  }

  void setLastText(String text) {
    lastRecognizedText = text;
    notifyListeners();
  }

  void setCurrentScreen(String screen) {
    if (currentScreen == screen) return;
    currentScreen = screen;
    notifyListeners();
  }

  void setPendingProposal(Map<String, dynamic>? proposal) {
    pendingProposal = proposal;
    notifyListeners();
  }
}
