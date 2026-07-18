import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';

enum ChatSubFeature { messages, enLigne, iaConversationnelle }

/// Chat sub-features — Messages · En ligne · IA (toujours visibles, soulignement bleu).
class ChatSubFeatureBar extends StatelessWidget {
  const ChatSubFeatureBar({
    super.key,
    required this.active,
    required this.onChanged,
  });

  final ChatSubFeature active;
  final ValueChanged<ChatSubFeature> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Row(
        children: [
          _Chip(
            label: 'Messages',
            icon: FunetSymbols.chat,
            selected: active == ChatSubFeature.messages,
            onTap: () => onChanged(ChatSubFeature.messages),
          ),
          const SizedBox(width: 8),
          _Chip(
            label: 'En ligne',
            icon: FunetSymbols.sensors,
            selected: active == ChatSubFeature.enLigne,
            onTap: () => onChanged(ChatSubFeature.enLigne),
          ),
          const SizedBox(width: 8),
          _Chip(
            label: 'IA',
            icon: FunetSymbols.autoAwesome,
            selected: active == ChatSubFeature.iaConversationnelle,
            onTap: () => onChanged(ChatSubFeature.iaConversationnelle),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? FunetColors.cyan : Colors.white.withOpacity(0.85);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FunetIcon(icon, size: 20, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              height: 3,
              width: selected ? 40 : 0,
              decoration: BoxDecoration(
                color: FunetColors.cyan,
                borderRadius: BorderRadius.circular(2),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: FunetColors.cyan.withOpacity(0.55),
                          blurRadius: 6,
                        ),
                      ]
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
