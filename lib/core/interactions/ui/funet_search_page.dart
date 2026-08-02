import 'package:flutter/material.dart';
import 'package:funet/core/data/interaction_mock_data.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_empty_state.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/core/widgets/funet_smart_input.dart';

class FunetSearchPage extends StatefulWidget {
  const FunetSearchPage({
    super.key,
    required this.scope,
    this.hint,
    this.initialQuery,
  });

  final FunetSearchScope scope;
  final String? hint;
  final String? initialQuery;

  @override
  State<FunetSearchPage> createState() => _FunetSearchPageState();
}

class _FunetSearchPageState extends State<FunetSearchPage> {
  late final TextEditingController _controller;
  late List<InteractionSearchResult> _results;

  @override
  void initState() {
    super.initState();
    final query = widget.initialQuery ?? '';
    _controller = TextEditingController(text: query);
    _results = InteractionMockData.globalSearch(query);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _scopeLabel {
    switch (widget.scope) {
      case FunetSearchScope.home:
        return 'Home';
      case FunetSearchScope.flow:
        return 'Flow';
      case FunetSearchScope.live:
        return 'LIVE';
      case FunetSearchScope.ranking:
        return 'Classement';
      case FunetSearchScope.explore:
        return 'Explore';
      case FunetSearchScope.chat:
        return 'Chat';
      case FunetSearchScope.discovert:
        return 'Discovert';
      case FunetSearchScope.profile:
        return 'Profils';
      case FunetSearchScope.fusion:
        return 'Fusion';
    }
  }

  void _runSearch(String query) {
    setState(() => _results = InteractionMockData.globalSearch(query));
  }

  @override
  Widget build(BuildContext context) {
    return FunetFullscreenScaffold(
      title: 'Recherche',
      subtitle: '$_scopeLabel · FUNET',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: FunetSmartInput(
              mode: FunetSmartInputMode.search,
              controller: _controller,
              hintText: widget.hint ?? 'Rechercher…',
              autofocus: true,
              minLines: 1,
              maxLines: 1,
              onChanged: _runSearch,
              onSubmit: (submit) {
                _controller.text = submit.text;
                _runSearch(submit.text);
              },
              leading: const Padding(
                padding: EdgeInsets.only(right: 4, bottom: 4),
                child: FunetIcon(
                  FunetSymbols.search,
                  color: FunetColorRoles.neutralIcon,
                ),
              ),
            ),
          ),
          Expanded(
            child: _results.isEmpty
                ? const FunetEmptyState.search(compact: true)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: _results.length,
                    itemBuilder: (_, i) {
                      final r = _results[i];
                      return ListTile(
                        leading:
                            Icon(r.icon, color: FunetColorRoles.neutralIcon),
                        title: Text(r.title),
                        subtitle: Text(
                          r.subtitle,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.55),
                            fontSize: 12,
                          ),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: FunetColorRoles.neutralSurfaceStrong,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            r.typeLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: FunetColorRoles.secondaryText,
                            ),
                          ),
                        ),
                        onTap: () => Navigator.pop(context),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
