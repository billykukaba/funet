import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_semantic_icon_colors.dart';
import 'package:funet/features/omni/presentation/omni_avatar_media_sheet.dart';

/// Panneau emoji messagerie classique — architecture prête pour GIF / stickers.
class FunetEmojiPanel extends StatefulWidget {
  const FunetEmojiPanel({
    super.key,
    required this.onSelect,
    this.onClose,
  });

  final ValueChanged<String> onSelect;
  final VoidCallback? onClose;

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<String> onSelect,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: FunetColorRoles.neutralSurfaceStrong,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(ctx).bottom,
        ),
        child: FunetEmojiPanel(
          onSelect: (e) {
            onSelect(e);
            Navigator.pop(ctx);
          },
          onClose: () => Navigator.pop(ctx),
        ),
      ),
    );
  }

  @override
  State<FunetEmojiPanel> createState() => _FunetEmojiPanelState();
}

class _FunetEmojiPanelState extends State<FunetEmojiPanel> {
  static const _categories = <String, List<String>>{
    'Récents': ['😀', '😂', '❤️', '🔥', '👍', '🎉'],
    'Smileys': [
      '😀', '😁', '😂', '🤣', '😊', '😍', '😘', '😎', '🤔', '😅', '😭', '😡',
    ],
    'Gestes': ['👍', '👎', '👏', '🙌', '🤝', '✌️', '🤞', '💪', '🙏'],
    'Cœurs': ['❤️', '🧡', '💛', '💚', '💙', '💜', '🖤', '🤍', '💔'],
  };

  // Architecture future — GIF / stickers / avatars (non chargés au démarrage).

  final _search = TextEditingController();
  var _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = <String, List<String>>{};
    for (final e in _categories.entries) {
      final list = e.value
          .where((x) => _query.isEmpty || x.contains(_query))
          .toList();
      if (list.isNotEmpty) filtered[e.key] = list;
    }

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.42,
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: FunetColorRoles.neutralBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 4, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _search,
                    onChanged: (v) => setState(() => _query = v.trim()),
                    decoration: InputDecoration(
                      hintText: 'Rechercher un emoji…',
                      prefixIcon: FunetIcon(
                        FunetSymbols.search,
                        color: FunetSemanticIconColors.inactive,
                        size: 20,
                      ),
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Fermer',
                  onPressed: widget.onClose,
                  icon: const FunetIcon(FunetSymbols.close),
                ),
              ],
            ),
          ),
          // Onglets futurs (GIF / stickers) — placeholders non chargés.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _Chip(label: 'Emojis', selected: true),
                const SizedBox(width: 6),
                _Chip(
                  label: 'Réactions 3D',
                  selected: false,
                  onTap: () => OmniAvatarMediaSheet.open(context),
                ),
                const SizedBox(width: 6),
                const _Chip(label: 'GIF', selected: false, enabled: false),
                const SizedBox(width: 6),
                const _Chip(label: 'Stickers', selected: false, enabled: false),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              children: [
                for (final e in filtered.entries) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 6),
                    child: Text(
                      e.key == 'Récents' ? e.key : e.key,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: FunetColorRoles.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final emoji in e.value)
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => widget.onSelect(emoji),
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: Center(
                              child: Text(emoji, style: const TextStyle(fontSize: 24)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    this.enabled = true,
    this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? FunetColorRoles.activeNavFill
              : FunetColorRoles.neutralSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? FunetColorRoles.activeNavBorder
                : FunetColorRoles.neutralBorderSubtle,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected
                ? FunetColorRoles.activeIndicator
                : FunetColorRoles.secondaryText,
          ),
        ),
        ),
      ),
    );
  }
}
