import 'package:flutter/material.dart';
import 'package:funet/core/data/interaction_mock_data.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/widgets/funet_smart_input.dart';
import 'package:funet/core/widgets/funet_voice_comment_tile.dart';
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

  void _submit(FunetSmartInputSubmit submit) {
    final text = submit.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _comments.add(
        InteractionComment(
          id: 'local-${DateTime.now().millisecondsSinceEpoch}',
          author: 'Vous',
          avatarUrl: 'https://picsum.photos/seed/funet-me/200',
          text: text,
          isMine: true,
          isVoice: submit.fromVoice,
          voiceDuration: submit.fromVoice
              ? Duration(
                  seconds: text.split(RegExp(r'\s+')).length.clamp(3, 45))
              : Duration.zero,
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
              if (c.isVoice) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FunetVoiceCommentTile(
                    author: c.author,
                    avatarUrl: c.avatarUrl,
                    transcript: c.text,
                    duration: c.voiceDuration.inSeconds > 0
                        ? c.voiceDuration
                        : const Duration(seconds: 12),
                    isMine: c.isMine,
                    onLike: () {},
                    onReply: () {},
                    onMore: () {},
                  ),
                );
              }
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
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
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
                                      ? FunetColorRoles.secondaryText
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
          child: FunetSmartInput(
            mode: FunetSmartInputMode.comment,
            controller: _controller,
            showJarvisImprove: true,
            onSubmit: _submit,
          ),
        ),
      ],
    );
  }
}
