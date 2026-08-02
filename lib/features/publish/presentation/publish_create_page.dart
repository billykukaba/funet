import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/features/publish/models/publish_type.dart';

class PublishCreatePage extends StatefulWidget {
  const PublishCreatePage({super.key, required this.type});

  final PublishType type;

  static void open(BuildContext context, PublishType type) {
    openFunetFullscreen(context, PublishCreatePage(type: type));
  }

  @override
  State<PublishCreatePage> createState() => _PublishCreatePageState();
}

class _PublishCreatePageState extends State<PublishCreatePage> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _publish() {
    Navigator.pop(context);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.type.label} publié sur FUNET'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FunetFullscreenScaffold(
      title: widget.type.label,
      subtitle: 'Création · ${widget.type.description}',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Container(
            height: 160,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: FunetColorRoles.neutralBorder),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  widget.type.icon,
                  size: 40,
                  color: FunetColorRoles.neutralIcon,
                ),
                const SizedBox(height: 8),
                Text(
                  'Aperçu ${widget.type.label}',
                  style: TextStyle(color: Colors.white.withOpacity(0.6)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            style: const TextStyle(color: Colors.white),
            decoration: _fieldDecoration('Titre'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bodyController,
            minLines: 4,
            maxLines: 8,
            style: const TextStyle(color: Colors.white),
            decoration: _fieldDecoration('Description / contenu'),
          ),
          if (widget.type == PublishType.discovert ||
              widget.type == PublishType.eventAnnouncement) ...[
            const SizedBox(height: 12),
            TextField(
              style: const TextStyle(color: Colors.white),
              decoration: _fieldDecoration('Date & heure de l\'événement'),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _publish,
            style: FilledButton.styleFrom(
              backgroundColor: FunetColorRoles.secondaryAction,
              foregroundColor: FunetColorRoles.onSecondaryAction,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Publier'),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
      filled: true,
      fillColor: Colors.white.withOpacity(0.06),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }
}
