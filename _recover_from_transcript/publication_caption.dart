import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Description de publication — typographie premium, hashtags / liens / Voir plus.
class PublicationCaption extends StatefulWidget {
  const PublicationCaption({
    super.key,
    required this.text,
    this.maxCollapsedLines = 3,
    this.style,
  });

  final String text;
  final int maxCollapsedLines;
  final TextStyle? style;

  @override
  State<PublicationCaption> createState() => _PublicationCaptionState();
}

class _PublicationCaptionState extends State<PublicationCaption> {
  var _expanded = false;

  static final _token = RegExp(
    r'(https?:\/\/[^\s]+)|(#\w+)|(@\w+)',
    caseSensitive: false,
  );

  @override
  Widget build(BuildContext context) {
    final base = widget.style ??
        TextStyle(
          color: Colors.white.withOpacity(0.88),
          fontSize: 14.5,
          height: 1.42,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.05,
        );

    final spans = _buildSpans(base);
    final rich = Text.rich(
      TextSpan(style: base, children: spans),
      maxLines: _expanded ? null : widget.maxCollapsedLines,
      overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        rich,
        if (!_expanded && widget.text.trim().length > 110)
          GestureDetector(
            onTap: () => setState(() => _expanded = true),
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Voir plus',
                style: TextStyle(
                  color: FunetColors.favoriteGold.withOpacity(0.9),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.1,
                ),
              ),
            ),
          ),
      ],
    );
  }

  List<InlineSpan> _buildSpans(TextStyle base) {
    final text = widget.text;
    final spans = <InlineSpan>[];
    var start = 0;
    for (final match in _token.allMatches(text)) {
      if (match.start > start) {
        spans.add(TextSpan(text: text.substring(start, match.start)));
      }
      final token = match.group(0)!;
      final isLink = token.startsWith('http');
      final isTag = token.startsWith('#') || token.startsWith('@');
      spans.add(
        TextSpan(
          text: token,
          style: base.copyWith(
            color: isLink || isTag
                ? FunetColorRoles.activeIndicator.withOpacity(0.95)
                : base.color,
            fontWeight: isTag ? FontWeight.w600 : base.fontWeight,
          ),
          recognizer: isLink
              ? (TapGestureRecognizer()..onTap = () {})
              : null,
        ),
      );
      start = match.end;
    }
    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }
    if (spans.isEmpty) {
      spans.add(TextSpan(text: text));
    }
    return spans;
  }
}
