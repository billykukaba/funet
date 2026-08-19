import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/voice/jarvis_voice_preferences.dart';
import 'package:funet/core/widgets/funet_action_tile.dart';
import 'package:funet/core/widgets/funet_premium_overlays.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/features/chat/presentation/jarvis/jarvis_conversation_models.dart';
import 'package:funet/features/chat/presentation/jarvis/jarvis_conversation_session.dart';

/// Panneau Conversations et projets Jarvis (drawer / side panel).
class JarvisWorkspacePanel extends StatefulWidget {
  const JarvisWorkspacePanel({
    super.key,
    required this.session,
    this.onClose,
  });

  final JarvisConversationSession session;
  final VoidCallback? onClose;

  static Future<void> open(
    BuildContext context, {
    required JarvisConversationSession session,
  }) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    if (wide) {
      return showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Fermer',
        barrierColor: Colors.black54,
        pageBuilder: (ctx, a1, a2) {
          return Align(
            alignment: Alignment.centerLeft,
            child: Material(
              color: FunetColorRoles.neutralSurfaceStrong,
              child: SizedBox(
                width: 360,
                height: double.infinity,
                child: SafeArea(
                  child: JarvisWorkspacePanel(
                    session: session,
                    onClose: () => Navigator.pop(ctx),
                  ),
                ),
              ),
            ),
          );
        },
      );
    }
    return Navigator.of(context).push(
      FunetFullscreenRoute(
        page: Scaffold(
          backgroundColor: FunetColors.background,
          appBar: AppBar(
            title: const Text('Conversations et projets'),
            leading: IconButton(
              tooltip: 'Retour',
              onPressed: () => Navigator.pop(context),
              icon: const FunetIcon(FunetSymbols.arrowBack),
            ),
          ),
          body: JarvisWorkspacePanel(session: session),
        ),
      ),
    );
  }

  @override
  State<JarvisWorkspacePanel> createState() => _JarvisWorkspacePanelState();
}

class _JarvisWorkspacePanelState extends State<JarvisWorkspacePanel>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _search = TextEditingController();

  JarvisConversationSession get _session => widget.session;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _session.addListener(_onSession);
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _session.removeListener(_onSession);
    _tabs.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onSession() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.onClose != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Conversations et projets Jarvis',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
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
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: TextField(
            controller: _search,
            decoration: InputDecoration(
              hintText: 'Rechercher titres, messages, projets…',
              prefixIcon: const FunetIcon(FunetSymbols.search),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Conversations'),
            Tab(text: 'Projets'),
            Tab(text: 'Corbeille'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _conversationsTab(),
              _projectsTab(),
              _trashTab(),
            ],
          ),
        ),
        const Divider(height: 1),
        _memorySection(),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: OutlinedButton.icon(
            onPressed: () {
              _session.newConversation();
              widget.onClose?.call();
              if (widget.onClose == null) Navigator.maybePop(context);
            },
            icon: const FunetIcon(FunetSymbols.add),
            label: const Text('Nouvelle conversation'),
          ),
        ),
      ],
    );
  }

  Widget _conversationsTab() {
    final grouped = _session.groupedHistory(query: _search.text);
    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
      children: [
        for (final bucket in JarvisHistoryBucket.values) ...[
          if (grouped[bucket]!.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
              child: Text(
                bucket.label,
                style: TextStyle(
                  color: FunetColorRoles.secondaryText,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
            for (final c in grouped[bucket]!) _conversationTile(c),
          ],
        ],
        if (_session.conversations.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Aucune conversation'),
          ),
      ],
    );
  }

  Widget _conversationTile(JarvisConversation c) {
    final selected = c.id == _session.active.id;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: selected
            ? FunetColorRoles.activeNavFill.withOpacity(0.35)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(FunetRadius.m),
        border: selected
            ? Border.all(
                color: FunetColorRoles.activeNavBorder.withOpacity(0.35),
              )
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: FunetPressable(
              onTap: () {
                _session.selectConversation(c.id);
                widget.onClose?.call();
                if (widget.onClose == null) Navigator.maybePop(context);
              },
              borderRadius: BorderRadius.circular(FunetRadius.m),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
                child: Row(
                  children: [
                    FunetIcon(
                      c.isPinned ? FunetSymbols.star : FunetSymbols.forum,
                      color: selected
                          ? FunetColorRoles.activeNavBorder
                          : FunetColorRoles.neutralIcon,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: FunetTypography.titleSmall(),
                          ),
                          Text(
                            c.preview,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: FunetTypography.bodySmall(
                              color: FunetColorRoles.tertiaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          FunetPopupMenu<String>(
            tooltip: 'Options de la conversation',
            onSelected: (v) => _onConversationAction(c, v),
            itemBuilder: (_) => [
              funetPopupItem(
                value: 'rename',
                label: 'Renommer',
                icon: FunetSymbols.edit,
              ),
              funetPopupItem(
                value: 'pin',
                label: c.isPinned ? 'Désépingler' : 'Épingler',
                icon: FunetSymbols.star,
              ),
              funetPopupItem(
                value: 'archive',
                label: c.isArchived ? 'Désarchiver' : 'Archiver',
                icon: FunetSymbols.history,
              ),
              funetPopupItem(
                value: 'project',
                label: 'Associer à un projet',
                icon: FunetSymbols.autoAwesome,
              ),
              funetPopupItem(
                value: 'delete',
                label: 'Supprimer',
                icon: FunetSymbols.delete,
                destructive: true,
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: FunetIcon(
                FunetSymbols.moreVert,
                color: FunetColorRoles.neutralIcon,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onConversationAction(
    JarvisConversation c,
    String action,
  ) async {
    switch (action) {
      case 'rename':
        final title = await _promptText(
          title: 'Renommer la conversation',
          initial: c.title,
        );
        if (title != null) _session.renameConversation(c.id, title);
      case 'pin':
        _session.pinConversation(c.id, pinned: !c.isPinned);
      case 'archive':
        _session.archiveConversation(c.id, archived: !c.isArchived);
      case 'project':
        await _pickProject(c);
      case 'delete':
        final ok = await _confirm(
          title: 'Supprimer cette conversation ?',
          body:
              'Elle sera déplacée vers la corbeille. Les autres conversations et projets ne seront pas supprimés.',
        );
        if (ok) {
          _session.moveConversationToTrash(c.id);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Conversation déplacée vers la corbeille',
              ),
              action: SnackBarAction(
                label: 'Annuler',
                onPressed: () => _session.restoreConversation(c.id),
              ),
            ),
          );
        }
    }
  }

  Future<void> _pickProject(JarvisConversation c) async {
    final projects = _session.projects;
    final choice = await showDialog<String?>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Associer à un projet'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, ''),
            child: const Text('Aucun projet'),
          ),
          for (final p in projects)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, p.id),
              child: Text(p.title),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, '__new__'),
            child: const Text('Créer un projet…'),
          ),
        ],
      ),
    );
    if (choice == null) return;
    if (choice == '__new__') {
      final title = await _promptText(title: 'Nouveau projet', initial: '');
      if (title == null || title.trim().isEmpty) return;
      final p = _session.createProject(title: title);
      _session.assignConversationToProject(c.id, p.id);
      return;
    }
    _session.assignConversationToProject(
      c.id,
      choice.isEmpty ? null : choice,
    );
  }

  Widget _projectsTab() {
    final q = _search.text.trim().toLowerCase();
    final list = _session.projects.where((p) {
      if (q.isEmpty) return true;
      return p.title.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
      children: [
        ListTile(
          leading: const FunetIcon(FunetSymbols.add),
          title: const Text('Créer un projet'),
          onTap: () async {
            final title =
                await _promptText(title: 'Nouveau projet', initial: '');
            if (title != null && title.trim().isNotEmpty) {
              _session.createProject(title: title);
            }
          },
        ),
        for (final p in list)
          ListTile(
            leading: FunetIcon(
              p.isPinned ? FunetSymbols.star : FunetSymbols.bookmark,
            ),
            title: Text(p.title),
            subtitle: Text(
              '${_session.conversationsForProject(p.id).length} conversation(s)',
              style: TextStyle(color: FunetColorRoles.tertiaryText),
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (v) => _onProjectAction(p, v),
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'rename', child: Text('Renommer')),
                PopupMenuItem(
                  value: 'pin',
                  child: Text(p.isPinned ? 'Désépingler' : 'Épingler'),
                ),
                const PopupMenuItem(
                  value: 'delete_project',
                  child: Text('Supprimer uniquement le projet'),
                ),
                const PopupMenuItem(
                  value: 'delete_all',
                  child: Text('Supprimer le projet et ses conversations'),
                ),
              ],
            ),
            onTap: () {
              final linked = _session.conversationsForProject(p.id);
              if (linked.isNotEmpty) {
                _session.selectConversation(linked.first.id);
                widget.onClose?.call();
                if (widget.onClose == null) Navigator.maybePop(context);
              }
            },
          ),
      ],
    );
  }

  Future<void> _onProjectAction(JarvisProject p, String action) async {
    switch (action) {
      case 'rename':
        final title =
            await _promptText(title: 'Renommer le projet', initial: p.title);
        if (title != null) _session.renameProject(p.id, title);
      case 'pin':
        _session.pinProject(p.id, pinned: !p.isPinned);
      case 'delete_project':
        final ok = await _confirm(
          title: 'Supprimer uniquement le projet ?',
          body: 'Les conversations liées resteront disponibles hors projet.',
        );
        if (ok) {
          _session.moveProjectToTrash(p.id, deleteLinkedConversations: false);
        }
      case 'delete_all':
        final ok = await _confirm(
          title: 'Supprimer le projet et ses conversations ?',
          body:
              'Le projet et toutes les conversations associées seront déplacés vers la corbeille.',
        );
        if (ok) {
          _session.moveProjectToTrash(p.id, deleteLinkedConversations: true);
        }
    }
  }

  Widget _trashTab() {
    final conv = _session.trashConversations;
    final proj = _session.trashProjects;
    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
      children: [
        if (conv.isEmpty && proj.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Corbeille vide'),
          ),
        for (final c in conv)
          ListTile(
            title: Text(c.title),
            subtitle: const Text('Conversation'),
            trailing: Wrap(
              children: [
                IconButton(
                  tooltip: 'Restaurer',
                  onPressed: () => _session.restoreConversation(c.id),
                  icon: const FunetIcon(FunetSymbols.refresh),
                ),
                IconButton(
                  tooltip: 'Supprimer définitivement',
                  onPressed: () async {
                    final ok = await _confirm(
                      title: 'Supprimer définitivement ?',
                      body: 'Cette conversation ne pourra pas être restaurée.',
                    );
                    if (ok) _session.permanentlyDeleteConversation(c.id);
                  },
                  icon: const FunetIcon(FunetSymbols.close),
                ),
              ],
            ),
          ),
        for (final p in proj)
          ListTile(
            title: Text(p.title),
            subtitle: const Text('Projet'),
            trailing: IconButton(
              tooltip: 'Restaurer',
              onPressed: () => _session.restoreProject(p.id),
              icon: const FunetIcon(FunetSymbols.refresh),
            ),
          ),
        if (conv.isNotEmpty || proj.isNotEmpty)
          TextButton(
            onPressed: () async {
              final ok = await _confirm(
                title: 'Vider la corbeille ?',
                body: 'Tous les éléments seront définitivement supprimés.',
              );
              if (ok) _session.emptyTrash();
            },
            child: const Text('Vider la corbeille'),
          ),
      ],
    );
  }

  Widget _memorySection() {
    final prefs = JarvisVoicePreferences.instance;
    return ExpansionTile(
      title: const Text('Ce que Jarvis retient'),
      subtitle: Text(
        prefs.memoryEnabled ? 'Mémoire activée (locale)' : 'Mémoire désactivée',
        style: TextStyle(color: FunetColorRoles.tertiaryText, fontSize: 12),
      ),
      children: [
        SwitchListTile(
          title: const Text('Activer la mémoire'),
          value: prefs.memoryEnabled,
          onChanged: (v) {
            prefs.setMemoryEnabled(v);
            setState(() {});
          },
        ),
        ListTile(
          title: const Text('Réponse vocale'),
          subtitle: Text(_replyLabel(prefs.replyPreference)),
          onTap: () async {
            final v = await showDialog<JarvisVoiceReplyPreference>(
              context: context,
              builder: (ctx) => SimpleDialog(
                title: const Text('Réponse vocale de Jarvis'),
                children: [
                  for (final p in JarvisVoiceReplyPreference.values)
                    SimpleDialogOption(
                      onPressed: () => Navigator.pop(ctx, p),
                      child: Text(_replyLabel(p)),
                    ),
                ],
              ),
            );
            if (v != null) {
              prefs.setReplyPreference(v);
              setState(() {});
            }
          },
        ),
        for (final e in prefs.memories.entries)
          ListTile(
            title: Text(e.key),
            subtitle: Text(e.value),
            trailing: IconButton(
              tooltip: 'Supprimer ce souvenir',
              onPressed: () {
                prefs.removeMemory(e.key);
                setState(() {});
              },
              icon: const FunetIcon(FunetSymbols.close, size: 18),
            ),
          ),
        TextButton(
          onPressed: () {
            prefs.clearMemory();
            setState(() {});
          },
          child: const Text('Effacer toute la mémoire'),
        ),
      ],
    );
  }

  String _replyLabel(JarvisVoiceReplyPreference p) {
    switch (p) {
      case JarvisVoiceReplyPreference.always:
        return 'Toujours';
      case JarvisVoiceReplyPreference.afterVoiceOnly:
        return 'Seulement après une question vocale';
      case JarvisVoiceReplyPreference.never:
        return 'Jamais automatiquement';
    }
  }

  Future<String?> _promptText({
    required String title,
    required String initial,
  }) async {
    final controller = TextEditingController(text: initial);
    try {
      return await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Titre'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  Future<bool> _confirm({required String title, required String body}) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
