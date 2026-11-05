import 'package:flutter/material.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/omni/agents/social/content_preview_client.dart';

/// Point d’entrée commun Aperçu IA (Home · Flow · Tendances · statuts).
Future<void> showFunetAiPreview(
  BuildContext context,
  PublicationContentContext content, {
  String? headerSubtitle,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF121212),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return _FunetAiPreviewSheet(
        content: content,
        headerSubtitle: headerSubtitle,
      );
    },
  );
}

/// Compat Tendances — délègue au sheet commun.
Future<void> showTendanceAiPreview(
  BuildContext context,
  TendancePublication publication, {
  TendanceTopic? topic,
}) {
  final type = switch (publication.type) {
    TendancePublicationType.photo => 'photo',
    TendancePublicationType.video => 'video',
    TendancePublicationType.live => 'live',
    TendancePublicationType.fuwrite => 'fuwrite',
    TendancePublicationType.account => 'account',
  };
  return showFunetAiPreview(
    context,
    PublicationContentContext(
      publicationId: publication.id,
      contentType: type,
      caption: publication.caption,
      authorName: publication.authorName,
      authorId: publication.authorUsername,
      mediaUrl: publication.mediaUrl,
      topicTitle: topic?.title,
      recommendationReason: publication.recommendationReason,
      language: publication.language,
    ),
  );
}

/// Ouverture depuis une publication Home / Flow.
Future<void> showPublicationAiPreview(
  BuildContext context,
  Publication post, {
  String contentType = 'publication',
}) {
  return showFunetAiPreview(
    context,
    PublicationContentContext(
      publicationId: post.id,
      contentType: contentType,
      caption: post.caption,
      authorName: post.authorName,
      mediaUrl: post.mediaUrl.isEmpty ? null : post.mediaUrl,
    ),
  );
}

class _FunetAiPreviewSheet extends StatefulWidget {
  const _FunetAiPreviewSheet({
    required this.content,
    this.headerSubtitle,
  });

  final PublicationContentContext content;
  final String? headerSubtitle;

  @override
  State<_FunetAiPreviewSheet> createState() => _FunetAiPreviewSheetState();
}

class _FunetAiPreviewSheetState extends State<_FunetAiPreviewSheet> {
  final _client = const ContentPreviewClient();
  final _input = TextEditingController();
  final _scroll = ScrollController();

  ContentPreviewResult? _result;
  var _loading = true;
  final _messages = <_ChatTurn>[];

  PublicationContentContext get content => widget.content;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _result = null;
      _messages.clear();
    });
    final result = await _client.analyze(content);
    if (!mounted) return;
    setState(() {
      _result = result;
      _loading = false;
    });
  }

  Future<void> _ask(String question) async {
    final q = question.trim();
    if (q.isEmpty || _result == null || _result!.hasError) return;
    setState(() {
      _messages.add(_ChatTurn(user: true, text: q));
      _input.clear();
    });
    final answer = await _client.followUp(
      conversationContextId: _result!.conversationContextId,
      question: q,
    );
    if (!mounted) return;
    setState(() => _messages.add(_ChatTurn(user: false, text: answer)));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final height = MediaQuery.sizeOf(context).height * 0.88;

    return SafeArea(
      child: SizedBox(
        height: height,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const FunetIcon(
                    FunetSymbols.autoAwesome,
                    color: FunetColors.funetBlue,
                    size: FunetIconSizes.normal,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Aperçu IA',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fermer',
                    onPressed: () => Navigator.pop(context),
                    icon: const FunetIcon(FunetSymbols.close),
                  ),
                ],
              ),
              Text(
                widget.headerSubtitle ??
                    'Discussion sur cette publication · ${content.authorName}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: FunetColorRoles.secondaryText,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _result == null || _result!.hasError
                        ? _errorState()
                        : ListView(
                            controller: _scroll,
                            children: [
                              _sectionTitle('Résumé'),
                              Text(_result!.summary, style: _bodyStyle),
                              const SizedBox(height: FunetSpacing.m),
                              _sectionTitle('À propos du contenu'),
                              Text(
                                _result!.contentUnderstanding,
                                style: _bodyStyle,
                              ),
                              const SizedBox(height: FunetSpacing.m),
                              _sectionTitle('À propos de l\'auteur'),
                              Text(_result!.authorContext, style: _bodyStyle),
                              const SizedBox(height: FunetSpacing.m),
                              _sectionTitle('Origine'),
                              Text(_result!.sourceContext, style: _bodyStyle),
                              if (_result!.detectedElements.isNotEmpty) ...[
                                const SizedBox(height: FunetSpacing.m),
                                _sectionTitle('Éléments importants'),
                                for (final e in _result!.detectedElements)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text('• $e', style: _bodyStyle),
                                  ),
                              ],
                              if (_result!.uncertainty.isNotEmpty) ...[
                                const SizedBox(height: FunetSpacing.m),
                                _sectionTitle('Incertitudes'),
                                for (final u in _result!.uncertainty)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text('• $u', style: _bodyStyle),
                                  ),
                              ],
                              const SizedBox(height: FunetSpacing.l),
                              const Divider(height: 1),
                              const SizedBox(height: FunetSpacing.m),
                              const Text(
                                'Posez une question sur ce contenu',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 8),
                              for (final m in _messages)
                                _bubble(m),
                              if (_messages.isEmpty) ...[
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    for (final s
                                        in _result!.suggestedQuestions.take(4))
                                      ActionChip(
                                        label: Text(
                                          s,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        onPressed: () => _ask(s),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
              ),
              if (!_loading && _result != null && !_result!.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _input,
                          minLines: 1,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Écrire votre question…',
                            filled: true,
                            fillColor: FunetColorRoles.neutralSurface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(22),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                          onSubmitted: _ask,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: () => _ask(_input.text),
                        icon: const FunetIcon(
                          FunetSymbols.send,
                          color: FunetColorRoles.onPrimaryAction,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _errorState() {
    return FunetEmptyLike(
      message: _result?.error ??
          'L\'Aperçu IA est momentanément indisponible.',
      onRetry: _load,
    );
  }

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700)),
      );

  TextStyle get _bodyStyle => const TextStyle(
        height: 1.35,
        color: FunetColorRoles.secondaryText,
        fontSize: 14,
      );

  Widget _bubble(_ChatTurn m) {
    return Align(
      alignment: m.user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        decoration: BoxDecoration(
          color: m.user
              ? FunetColors.funetBlue.withValues(alpha: 0.25)
              : FunetColorRoles.neutralSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
        ),
        child: Text(m.text, style: _bodyStyle.copyWith(color: Colors.white)),
      ),
    );
  }
}

class _ChatTurn {
  const _ChatTurn({required this.user, required this.text});
  final bool user;
  final String text;
}

class FunetEmptyLike extends StatelessWidget {
  const FunetEmptyLike({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: FunetColorRoles.secondaryText),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}
