import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';

/// Assistance rédaction locale (aperçu obligatoire — jamais d’envoi auto).
Future<String?> showFunetJarvisImproveSheet(
  BuildContext context, {
  required String sourceText,
}) async {
  final text = sourceText.trim();
  if (text.isEmpty) return null;

  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: FunetColorRoles.neutralSurfaceStrong,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) {
      var preview = text;
      var action = 'corriger';

      String transform(String kind) {
        switch (kind) {
          case 'raccourcir':
            final words = text.split(RegExp(r'\s+'));
            return words.take(12).join(' ');
          case 'développer':
            return '$text — avec un peu plus de contexte et de clarté.';
          case 'poli':
            return 'Bonjour, $text Merci.';
          case 'pro':
            return text.replaceAll(RegExp(r'!+'), '.').trim();
          case 'amusant':
            return '$text ✨';
          case 'résumer':
            return text.length <= 80 ? text : '${text.substring(0, 77)}…';
          case 'traduire':
            return '[EN] $text';
          case 'corriger':
          default:
            return text.replaceAll('  ', ' ').replaceAll(' ,', ',').trim();
        }
      }

      return StatefulBuilder(
        builder: (context, setModal) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const FunetIcon(FunetSymbols.autoAwesome),
                    const SizedBox(width: 8),
                    Text(
                      'Améliorer avec Jarvis',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Aperçu local — non connecté au backend. Rien n’est envoyé automatiquement.',
                  style: TextStyle(
                    color: FunetColorRoles.tertiaryText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final a in [
                      'corriger',
                      'raccourcir',
                      'développer',
                      'poli',
                      'pro',
                      'amusant',
                      'résumer',
                      'traduire',
                    ])
                      ChoiceChip(
                        label: Text(a),
                        selected: action == a,
                        onSelected: (_) {
                          setModal(() {
                            action = a;
                            preview = transform(a);
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: FunetColorRoles.neutralSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: FunetColorRoles.neutralBorderSubtle,
                    ),
                  ),
                  child: Text(preview),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Annuler'),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, preview),
                      child: const Text('Remplacer'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
