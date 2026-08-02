import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/voice/speech_to_text_service.dart';
import 'package:funet/core/widgets/funet_classic_mic_button.dart';
import 'package:funet/core/widgets/funet_jarvis_improve_sheet.dart';
import 'package:funet/core/widgets/funet_voice_pulse.dart';

/// Modes du champ de saisie universel FUNET.
enum FunetSmartInputMode {
  message,
  jarvis,
  comment,
  search,
  post,
  live,
  fusion,
  reply,
}

/// Résultat d’une saisie (texte ou voix transcrite).
class FunetSmartInputSubmit {
  const FunetSmartInputSubmit({
    required this.text,
    required this.fromVoice,
  });

  final String text;
  final bool fromVoice;
}

/// Saisie universelle : micro si vide, Envoyer si texte non vide (trim).
class FunetSmartInput extends StatefulWidget {
  const FunetSmartInput({
    super.key,
    required this.mode,
    this.controller,
    this.focusNode,
    this.hintText,
    this.enabled = true,
    this.enableVoice = true,
    this.minLines = 1,
    this.maxLines = 4,
    this.autofocus = false,
    this.textInputAction,
    this.onChanged,
    this.onSubmit,
    this.onVoiceListeningChanged,
    this.onEmptyAction,
    this.leading,
    this.trailingBeforeAction,
    this.fillColor,
    this.dense = false,
    this.showJarvisImprove = false,
    this.enterToSend = false,
  });

  final FunetSmartInputMode mode;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final bool enabled;
  final bool enableVoice;
  final int minLines;
  final int maxLines;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<FunetSmartInputSubmit>? onSubmit;
  final ValueChanged<bool>? onVoiceListeningChanged;
  /// Micro messagerie classique (message vocal) — distinct du STT Jarvis.
  final VoidCallback? onEmptyAction;
  final Widget? leading;
  /// Emoji / galerie — placés avant Micro/Envoyer.
  final Widget? trailingBeforeAction;
  final Color? fillColor;
  final bool dense;
  final bool showJarvisImprove;
  /// Web messagerie : Entrée envoie, Maj+Entrée = nouvelle ligne.
  final bool enterToSend;

  @override
  State<FunetSmartInput> createState() => FunetSmartInputState();
}

class FunetSmartInputState extends State<FunetSmartInput> {
  late final TextEditingController _controller;
  late final FocusNode _focus;
  var _ownsController = false;
  var _ownsFocus = false;
  var _hasSendable = false;
  var _listening = false;
  final _stt = SpeechToTextService();

  bool get hasSendableText => _controller.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _ownsFocus = widget.focusNode == null;
    _focus = widget.focusNode ?? FocusNode();
    _hasSendable = hasSendableText;
    _controller.addListener(_onText);
  }

  @override
  void dispose() {
    _controller.removeListener(_onText);
    if (_listening) {
      _stt.stop();
    }
    if (_ownsFocus) _focus.dispose();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  void _onText() {
    final next = hasSendableText;
    if (next != _hasSendable) {
      setState(() => _hasSendable = next);
    }
    widget.onChanged?.call(_controller.text);
  }

  String get _resolvedHint {
    if (widget.hintText != null) return widget.hintText!;
    switch (widget.mode) {
      case FunetSmartInputMode.message:
      case FunetSmartInputMode.reply:
        return 'Message…';
      case FunetSmartInputMode.jarvis:
        return 'Demandez quelque chose à Jarvis…';
      case FunetSmartInputMode.comment:
        return 'Ajouter un commentaire…';
      case FunetSmartInputMode.search:
        return 'Rechercher…';
      case FunetSmartInputMode.post:
        return 'Quoi de neuf ?';
      case FunetSmartInputMode.live:
        return 'Commenter le Live…';
      case FunetSmartInputMode.fusion:
        return 'Message Fusion…';
    }
  }

  void _submit({required bool fromVoice}) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSubmit?.call(
      FunetSmartInputSubmit(text: text, fromVoice: fromVoice),
    );
  }

  Future<void> _startVoice() async {
    if (widget.onEmptyAction != null) {
      widget.onEmptyAction!();
      return;
    }
    if (!widget.enableVoice || _listening || !widget.enabled) return;

    setState(() => _listening = true);
    widget.onVoiceListeningChanged?.call(true);

    final result = await showFunetVoicePulseSheet(
      context,
      stt: _stt,
      mode: widget.mode,
    );

    if (!mounted) return;
    setState(() => _listening = false);
    widget.onVoiceListeningChanged?.call(false);

    if (result == null || result.cancelled) return;

    final text = result.transcript.trim();
    if (text.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aucune parole n’a été détectée.'),
        ),
      );
      return;
    }

    _controller.text = text;
    _controller.selection = TextSelection.collapsed(offset: text.length);

    final autoSend = widget.mode == FunetSmartInputMode.jarvis ||
        widget.mode == FunetSmartInputMode.search ||
        result.sendImmediately;

    if (autoSend) {
      _submit(fromVoice: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final switchDuration =
        FunetMotion.duration(context, const Duration(milliseconds: 180));
    // Messagerie classique : bouton un peu plus compact, aligné emoji/galerie.
    final actionSize = widget.dense
        ? 38.0
        : widget.mode == FunetSmartInputMode.message
            ? 36.0
            : 44.0;

    Widget field = TextField(
      controller: _controller,
      focusNode: _focus,
      enabled: widget.enabled && !_listening,
      autofocus: widget.autofocus,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      textInputAction: widget.textInputAction ??
          (widget.enterToSend
              ? TextInputAction.send
              : widget.mode == FunetSmartInputMode.search
                  ? TextInputAction.search
                  : TextInputAction.newline),
      onSubmitted: (_) {
        if (widget.enterToSend && hasSendableText) {
          _submit(fromVoice: false);
        }
      },
      style: const TextStyle(
        color: FunetColorRoles.textPrimary,
        fontSize: 15,
      ),
      decoration: InputDecoration(
        hintText: _resolvedHint,
        hintStyle: TextStyle(color: FunetColorRoles.tertiaryText),
        filled: true,
        fillColor: widget.fillColor ?? FunetColorRoles.neutralSurface,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: widget.dense ? 10 : 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(
            color: FunetColorRoles.neutralBorderSubtle,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(
            color: FunetColorRoles.neutralBorderSubtle,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(
            color: FunetColorRoles.activeNavBorder,
            width: 1.4,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(
            color: FunetColorRoles.neutralBorderSubtle,
          ),
        ),
      ),
    );

    if (widget.enterToSend) {
      field = CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.enter): () {
            if (hasSendableText) _submit(fromVoice: false);
          },
          const SingleActivator(LogicalKeyboardKey.enter, shift: true): () {
            final t = _controller;
            final sel = t.selection;
            final next = '${t.text.substring(0, sel.start)}\n'
                '${t.text.substring(sel.end)}';
            t.value = TextEditingValue(
              text: next,
              selection: TextSelection.collapsed(offset: sel.start + 1),
            );
          },
        },
        child: field,
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (widget.leading != null) widget.leading!,
        Expanded(child: field),
        const SizedBox(width: 4),
        if (widget.trailingBeforeAction != null) ...[
          widget.trailingBeforeAction!,
          const SizedBox(width: 2),
        ],
        if (widget.showJarvisImprove && _hasSendable)
          IconButton(
            tooltip: 'Améliorer avec Jarvis',
            onPressed: widget.enabled
                ? () async {
                    final improved = await showFunetJarvisImproveSheet(
                      context,
                      sourceText: _controller.text,
                    );
                    if (improved != null && mounted) {
                      _controller.text = improved;
                      _controller.selection = TextSelection.collapsed(
                        offset: improved.length,
                      );
                    }
                  }
                : null,
            icon: const FunetIcon(
              FunetSymbols.autoAwesome,
              size: 20,
              color: FunetColorRoles.neutralIcon,
            ),
          ),
        SizedBox(
          width: actionSize,
          height: actionSize,
          child: AnimatedSwitcher(
            duration: switchDuration,
            switchInCurve: FunetMotion.curve(context),
            switchOutCurve: FunetMotion.curve(context),
            transitionBuilder: (child, animation) {
              final rotated = Tween<double>(begin: 0.85, end: 1).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              );
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: rotated,
                  child: RotationTransition(
                    turns: Tween<double>(begin: -0.04, end: 0).animate(animation),
                    child: child,
                  ),
                ),
              );
            },
            child: _hasSendable
                ? _FunetSendButton(
                    key: const ValueKey('smart-send'),
                    size: actionSize,
                    enabled: widget.enabled,
                    onPressed: () => _submit(fromVoice: false),
                  )
                : widget.mode == FunetSmartInputMode.message
                    ? FunetClassicMicButton(
                        key: const ValueKey('classic-mic'),
                        size: actionSize,
                        enabled: widget.enabled &&
                            (widget.enableVoice ||
                                widget.onEmptyAction != null),
                        onPressed: _startVoice,
                      )
                    : FunetVoicePulseButton(
                        key: const ValueKey('smart-mic'),
                        enabled: widget.enabled &&
                            (widget.enableVoice ||
                                widget.onEmptyAction != null),
                        listening: _listening,
                        size: actionSize,
                        whiteCircle:
                            widget.mode == FunetSmartInputMode.jarvis,
                        onPressed: _startVoice,
                      ),
          ),
        ),
      ],
    );
  }
}

/// Bouton Envoyer — avion papier, pas une icône Lecture / Play.
class _FunetSendButton extends StatefulWidget {
  const _FunetSendButton({
    super.key,
    required this.size,
    required this.enabled,
    required this.onPressed,
  });

  final double size;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  State<_FunetSendButton> createState() => _FunetSendButtonState();
}

class _FunetSendButtonState extends State<_FunetSendButton> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Envoyer',
      child: GestureDetector(
        onTapDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: widget.enabled
            ? (_) {
                setState(() => _pressed = false);
                widget.onPressed();
              }
            : null,
        onTapCancel:
            widget.enabled ? () => setState(() => _pressed = false) : null,
        child: AnimatedScale(
          scale: _pressed ? 0.90 : 1,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          child: Material(
            color: widget.enabled
                ? FunetColorRoles.primaryAction
                : FunetColorRoles.primaryAction.withOpacity(0.45),
            shape: const CircleBorder(),
            elevation: 0,
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: Center(
                child: Transform.translate(
                  // Centrage optique de l’avion papier.
                  offset: const Offset(1.2, -0.5),
                  child: Transform.rotate(
                    angle: -0.55,
                    child: Icon(
                      Icons.send_rounded,
                      size: widget.size * 0.48,
                      color: FunetColorRoles.onPrimaryAction,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Raccourci clavier Ctrl+Entrée pour envoyer (Jarvis / message).
class FunetSmartInputShortcuts extends StatelessWidget {
  const FunetSmartInputShortcuts({
    super.key,
    required this.onSend,
    required this.child,
  });

  final VoidCallback onSend;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter, control: true): onSend,
      },
      child: child,
    );
  }
}
