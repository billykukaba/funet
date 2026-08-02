import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/features/chat/presentation/jarvis/jarvis_conversation_models.dart';

/// Actions sous une réponse Jarvis terminée.
class JarvisMessageActions extends StatelessWidget {
  const JarvisMessageActions({
    super.key,
    required this.message,
    required this.onCopy,
    required this.onUseful,
    required this.onNotUseful,
    required this.onRegenerate,
    required this.onListen,
    this.listening = false,
  });

  final JarvisChatMessage message;
  final VoidCallback onCopy;
  final VoidCallback onUseful;
  final VoidCallback onNotUseful;
  final VoidCallback onRegenerate;
  final VoidCallback onListen;
  final bool listening;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 2,
      runSpacing: 2,
      children: [
        _Action(
          icon: FunetSymbols.copy,
          label: 'Copier',
          onTap: onCopy,
        ),
        _Action(
          icon: FunetSymbols.thumbUp,
          label: 'Utile',
          active: message.feedback == JarvisFeedback.useful,
          onTap: onUseful,
        ),
        _Action(
          icon: FunetSymbols.thumbDown,
          label: 'Pas utile',
          active: message.feedback == JarvisFeedback.notUseful,
          onTap: onNotUseful,
        ),
        _Action(
          icon: FunetSymbols.refresh,
          label: 'Régénérer',
          onTap: onRegenerate,
        ),
        _Action(
          icon: listening ? FunetSymbols.stop : FunetSymbols.volumeUp,
          label: listening ? 'Arrêter' : 'Écouter',
          active: listening,
          onTap: onListen,
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color =
        active ? FunetColorRoles.activeIndicator : FunetColorRoles.neutralIcon;

    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: FunetPressable(
          onTap: onTap,
          scale: 0.94,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FunetIcon(icon, size: 16, color: color),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> copyJarvisText(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Réponse copiée'),
      behavior: SnackBarBehavior.floating,
      duration: Duration(seconds: 2),
    ),
  );
}
