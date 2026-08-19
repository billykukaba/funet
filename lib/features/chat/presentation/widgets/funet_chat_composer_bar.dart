import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_smart_input.dart';
import 'package:funet/features/chat/presentation/widgets/funet_emoji_panel.dart';

/// Barre de saisie conversationnelle FUNET (style Telegram).
///
/// Pilule blanche : emoji · champ · pièce jointe  
/// Bouton rond bleu : micro (vide) / envoi (texte).
///
/// Utilisée **uniquement** sur [ConversationPage].
class FunetChatComposerBar extends StatefulWidget {
  const FunetChatComposerBar({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onCamera,
    required this.onVoiceMessage,
    this.focusNode,
    this.enabled = true,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<FunetSmartInputSubmit> onSend;
  final VoidCallback onCamera;
  final VoidCallback onVoiceMessage;
  final bool enabled;

  /// Bleu action (micro / envoi).
  static const actionBlue = Color(0xFF2A87CE);

  @override
  State<FunetChatComposerBar> createState() => _FunetChatComposerBarState();
}

class _FunetChatComposerBarState extends State<FunetChatComposerBar> {
  late final FocusNode _focus;
  var _ownsFocus = false;

  bool get _hasText => widget.controller.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode != null) {
      _focus = widget.focusNode!;
    } else {
      _focus = FocusNode();
      _ownsFocus = true;
    }
    widget.controller.addListener(_onText);
  }

  @override
  void didUpdateWidget(covariant FunetChatComposerBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onText);
      widget.controller.addListener(_onText);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onText);
    if (_ownsFocus) _focus.dispose();
    super.dispose();
  }

  void _onText() {
    if (mounted) setState(() {});
  }

  void _insertEmoji(String emoji) {
    final c = widget.controller;
    final text = c.text;
    final sel = c.selection;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    final next = text.replaceRange(start, end, emoji);
    c.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start + emoji.length),
    );
  }

  void _submit() {
    final text = widget.controller.text.trim();
    if (text.isEmpty || !widget.enabled) return;
    widget.onSend(FunetSmartInputSubmit(text: text, fromVoice: false));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final enabled = widget.enabled;
    final hasText = _hasText;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        8,
        6,
        8,
        8 + bottomInset.clamp(4.0, 24.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 50),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: 'Emoji',
                    onPressed: enabled
                        ? () => FunetEmojiPanel.show(
                              context,
                              onSelect: _insertEmoji,
                            )
                        : null,
                    icon: Icon(
                      Icons.sentiment_satisfied_alt_rounded,
                      color: enabled ? Colors.grey : Colors.grey.shade400,
                    ),
                  ),
                  Expanded(
                    child: CallbackShortcuts(
                      bindings: {
                        const SingleActivator(LogicalKeyboardKey.enter): () {
                          if (hasText) _submit();
                        },
                        const SingleActivator(
                          LogicalKeyboardKey.enter,
                          shift: true,
                        ): () {
                          final t = widget.controller;
                          final sel = t.selection;
                          final start = sel.isValid ? sel.start : t.text.length;
                          final end = sel.isValid ? sel.end : t.text.length;
                          final next =
                              '${t.text.substring(0, start)}\n${t.text.substring(end)}';
                          t.value = TextEditingValue(
                            text: next,
                            selection:
                                TextSelection.collapsed(offset: start + 1),
                          );
                        },
                      },
                      child: TextField(
                        controller: widget.controller,
                        focusNode: _focus,
                        enabled: enabled,
                        minLines: 1,
                        maxLines: 6,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _submit(),
                        style: const TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 16,
                          height: 1.3,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Message',
                          hintStyle: TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 0,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Pièce jointe',
                    onPressed: enabled ? widget.onCamera : null,
                    icon: Transform.rotate(
                      angle: 0.6,
                      child: Icon(
                        Icons.attach_file_rounded,
                        color: enabled ? Colors.grey : Colors.grey.shade400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _ActionCircle(
            hasText: hasText,
            enabled: enabled,
            onPressed: !enabled
                ? null
                : hasText
                    ? _submit
                    : widget.onVoiceMessage,
          ),
        ],
      ),
    );
  }
}

class _ActionCircle extends StatelessWidget {
  const _ActionCircle({
    required this.hasText,
    required this.enabled,
    this.onPressed,
  });

  final bool hasText;
  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final duration = FunetMotion.duration(context, FunetMotion.fast);
    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeOutCubic,
      height: 50,
      width: 50,
      decoration: BoxDecoration(
        color: enabled
            ? FunetChatComposerBar.actionBlue
            : FunetChatComposerBar.actionBlue.withOpacity(0.45),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: FunetChatComposerBar.actionBlue.withOpacity(0.28),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          tooltip: hasText ? 'Envoyer' : 'Message vocal',
          onPressed: onPressed,
          icon: AnimatedSwitcher(
            duration: duration,
            switchInCurve: Curves.easeOutBack,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: anim,
              child: child,
            ),
            child: FunetIcon(
              hasText ? FunetSymbols.send : FunetSymbols.mic,
              key: ValueKey(hasText ? 'send' : 'mic'),
              color: Colors.white,
              size: hasText ? 22 : 24,
              filled: true,
            ),
          ),
        ),
      ),
    );
  }
}
