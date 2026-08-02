import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/features/auth/assistance/auth_assistant.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

/// Assistant de connexion discret — texte + vocal, hors logique métier.
class AuthLoginAssistant extends StatefulWidget {
  const AuthLoginAssistant({
    super.key,
    required this.onSuggestedAction,
    this.contextInfo = const AuthAssistantContext(),
  });

  final void Function(String action) onSuggestedAction;
  final AuthAssistantContext contextInfo;

  @override
  State<AuthLoginAssistant> createState() => _AuthLoginAssistantState();
}

class _AuthLoginAssistantState extends State<AuthLoginAssistant>
    with SingleTickerProviderStateMixin {
  final _engine = const LocalAuthAssistantEngine();
  final _speech = stt.SpeechToText();
  final _textCtrl = TextEditingController();

  late final AnimationController _pulse;
  var _open = false;
  var _listening = false;
  var _speechReady = false;
  String? _reply;
  String? _a11yHint;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: FunetMotion.pulse,
    )..repeat(reverse: true);
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    try {
      _speechReady = await _speech.initialize(
        onError: (_) {
          if (mounted) setState(() => _listening = false);
        },
        onStatus: (status) {
          if (!mounted) return;
          if (status == 'done' || status == 'notListening') {
            setState(() => _listening = false);
          }
        },
      );
    } catch (_) {
      _speechReady = false;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _pulse.dispose();
    _textCtrl.dispose();
    _speech.stop();
    super.dispose();
  }

  AuthAssistantLocale get _locale =>
      AuthAssistantLocale.resolve(Localizations.maybeLocaleOf(context));

  void _togglePanel() {
    setState(() => _open = !_open);
    if (_open && _reply == null) {
      final r = _engine.respond(
        '',
        locale: _locale,
        context: widget.contextInfo,
      );
      _reply = r.message;
      _a11yHint = r.accessibilityHint;
    }
  }

  Future<void> _ask(String raw) async {
    final reply = _engine.respond(
      raw,
      locale: _locale,
      context: widget.contextInfo,
    );
    setState(() {
      _reply = reply.message;
      _a11yHint = reply.accessibilityHint;
      _open = true;
    });
    if (reply.suggestedAction != null) {
      widget.onSuggestedAction(reply.suggestedAction!);
    }
    // Extension TTS future.
    await AuthAssistantAccessibility.speakLater(reply.message);
  }

  Future<void> _toggleListen() async {
    if (!_speechReady) {
      await _ask('aide');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Micro indisponible — utilisez le champ texte de l’assistant.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_listening) {
      await _speech.stop();
      setState(() => _listening = false);
      return;
    }

    setState(() {
      _listening = true;
      _open = true;
    });
    await _speech.listen(
      localeId: _locale.code == 'en-US' ? 'en_US' : 'fr_FR',
      onResult: (result) {
        if (!result.finalResult) return;
        final words = result.recognizedWords.trim();
        if (words.isEmpty) return;
        _textCtrl.text = words;
        _ask(words);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Positioned(
      right: 16,
      bottom: 16 + bottom,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_open) ...[
            _AssistantPanel(
              controller: _textCtrl,
              reply: _reply,
              a11yHint: _a11yHint,
              listening: _listening,
              onSend: () {
                final t = _textCtrl.text.trim();
                if (t.isEmpty) return;
                _ask(t);
              },
              onClose: () => setState(() => _open = false),
            ),
            const SizedBox(height: 10),
          ],
          _AssistantOrb(
            pulse: _pulse,
            listening: _listening,
            open: _open,
            onTap: _togglePanel,
            onLongPress: _toggleListen,
          ),
        ],
      ),
    );
  }
}

class _AssistantOrb extends StatelessWidget {
  const _AssistantOrb({
    required this.pulse,
    required this.listening,
    required this.open,
    required this.onTap,
    required this.onLongPress,
  });

  final AnimationController pulse;
  final bool listening;
  final bool open;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Assistant de connexion FUNET. Appui : texte. Appui long : vocal.',
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: AnimatedBuilder(
          animation: pulse,
          builder: (context, child) {
            final glow = listening ? 0.55 + pulse.value * 0.35 : 0.28;
            return Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    FunetColors.funetBlue.withOpacity(0.95),
                    const Color(0xFF0A2A4A),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: FunetColors.funetBlue.withOpacity(glow * 0.55),
                    blurRadius: listening ? 18 : 12,
                    spreadRadius: listening ? 1.5 : 0.4,
                  ),
                ],
                border: Border.all(
                  color: Colors.white.withOpacity(open ? 0.35 : 0.18),
                ),
              ),
              child: child,
            );
          },
          child: FunetIcon(
            listening ? FunetSymbols.mic : FunetSymbols.autoAwesome,
            color: FunetColors.white,
            size: 22,
            filled: true,
          ),
        ),
      ),
    );
  }
}

class _AssistantPanel extends StatelessWidget {
  const _AssistantPanel({
    required this.controller,
    required this.onSend,
    required this.onClose,
    required this.listening,
    this.reply,
    this.a11yHint,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onClose;
  final bool listening;
  final String? reply;
  final String? a11yHint;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final panelW = (width - 48).clamp(240.0, 320.0);

    return Semantics(
      liveRegion: true,
      label: a11yHint ?? 'Réponse assistant',
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: panelW,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          decoration: BoxDecoration(
            color: const Color(0xE6121822),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: FunetColorRoles.neutralBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      listening ? 'Écoute…' : 'Assistant FUNET',
                      style: FunetTypography.labelMedium(),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: onClose,
                    icon: const FunetIcon(FunetSymbols.close, size: 18),
                    tooltip: 'Fermer',
                  ),
                ],
              ),
              if (reply != null) ...[
                Text(
                  reply!,
                  style: FunetTypography.bodySmall(
                    color: FunetColorRoles.secondaryText,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      style: FunetTypography.bodySmall(),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'Posez une question…',
                        hintStyle: FunetTypography.labelSmall(),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                      ),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => onSend(),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: onSend,
                    icon: const FunetIcon(
                      FunetSymbols.send,
                      size: 20,
                      color: FunetColors.funetBlue,
                    ),
                    tooltip: 'Envoyer',
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Appui long sur la sphère = vocal',
                style: FunetTypography.labelSmall(
                  color: FunetColorRoles.tertiaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
