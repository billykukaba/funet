import 'package:flutter/material.dart';
import 'package:funet/core/data/interaction_mock_data.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';

void showFunetCommentsSheet(
  BuildContext context, {
  required FunetContentTarget target,
}) {
  showFunetSheet(
    context,
    child: _FunetCommentsSheet(target: target),
  );
}

class _FunetCommentsSheet extends StatefulWidget {
  const _FunetCommentsSheet({required this.target});

  final FunetContentTarget target;

  @override
  State<_FunetCommentsSheet> createState() => _FunetCommentsSheetState();
}

class _FunetCommentsSheetState extends State<_FunetCommentsSheet> {
  final _controller = TextEditingController();
  late List<InteractionComment> _comments;

  @override
  void initState() {
    super.initState();
    _comments = List.of(InteractionMockData.commentsFor(widget.target.id));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _comments.add(
        InteractionComment(
          id: 'local-${DateTime.now().millisecondsSinceEpoch}',
          author: 'Vous',
          avatarUrl: 'https://picsum.photos/seed/funet-me/200',
          text: text,
          isMine: true,
        ),
      );
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FunetSheetHeader(
          title: 'Commentaires',
          subtitle: widget.target.title,
        ),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _comments.length,
            itemBuilder: (_, i) {
              final c = _comments[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundImage: NetworkImage(c.avatarUrl),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: c.isMine
                              ? FunetColors.cyan.withOpacity(0.14)
                              : Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              color: Colors.white,
                              height: 1.35,
                            ),
                            children: [
                              TextSpan(
                                text: '${c.author}\n',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: c.isMine
                                      ? FunetColors.cyan
                                      : Colors.white,
                                ),
                              ),
                              TextSpan(text: c.text),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  style: const TextStyle(color: Colors.white),
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: 'Ajouter un commentaire…',
                    hintStyle: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.06),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _send,
                style: IconButton.styleFrom(
                  backgroundColor: FunetColors.cyan.withOpacity(0.22),
                  foregroundColor: FunetColors.cyan,
                ),
                icon: const FunetIcon(FunetSymbols.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
