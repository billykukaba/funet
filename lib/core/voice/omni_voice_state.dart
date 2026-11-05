import 'package:flutter/foundation.dart';
import 'package:funet/core/voice/omni_voice_session_phase.dart';

/// Observable state for continuous Omni voice mode.
class OmniVoiceState extends ChangeNotifier {
  bool isOmniListening = false;
  bool isOmniProcessing = false;
  bool isOmniSpeaking = false;
  bool isOmniMicReady = false;
  bool userPausedListening = false;
  OmniVoiceSessionPhase sessionPhase = OmniVoiceSessionPhase.idle;
  String lastRecognizedText = '';
  String speechText = '';
  String currentScreen = 'home';
  Map<String, dynamic>? pendingProposal;

  /// Mic appears available to the user (ready, not paused, not speaking).
  bool get isOmniMicActive =>
      isOmniMicReady &&
      !userPausedListening &&
      sessionPhase != OmniVoiceSessionPhase.speaking;

  void setSessionPhase(OmniVoiceSessionPhase phase) {
    if (sessionPhase == phase) return;
    sessionPhase = phase;
    isOmniListening = phase == OmniVoiceSessionPhase.listening ||
        phase == OmniVoiceSessionPhase.restarting;
    notifyListeners();
  }

  void setListening(bool value) {
    if (value) {
      setSessionPhase(OmniVoiceSessionPhase.listening);
    } else if (sessionPhase == OmniVoiceSessionPhase.listening ||
        sessionPhase == OmniVoiceSessionPhase.restarting) {
      setSessionPhase(OmniVoiceSessionPhase.idle);
    }
  }

  void setProcessing(bool value) {
    if (isOmniProcessing == value) return;
    isOmniProcessing = value;
    if (value) {
      setSessionPhase(OmniVoiceSessionPhase.processing);
    } else if (sessionPhase == OmniVoiceSessionPhase.processing) {
      setSessionPhase(OmniVoiceSessionPhase.idle);
    }
    notifyListeners();
  }

  void setSpeaking(bool value, {String text = ''}) {
    final nextText = value ? text : '';
    if (isOmniSpeaking == value && speechText == nextText) return;
    speechText = nextText;
    isOmniSpeaking = value;
    if (value) {
      setSessionPhase(OmniVoiceSessionPhase.speaking);
    } else if (sessionPhase == OmniVoiceSessionPhase.speaking) {
      setSessionPhase(OmniVoiceSessionPhase.idle);
    }
    notifyListeners();
  }

  void setMicReady(bool value) {
    if (isOmniMicReady == value) return;
    isOmniMicReady = value;
    notifyListeners();
  }

  void setUserPaused(bool value) {
    if (userPausedListening == value) return;
    userPausedListening = value;
    if (value) {
      setSessionPhase(OmniVoiceSessionPhase.idle);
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
