import 'package:flutter/material.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_loader.dart';

/// Carte Goal & Collaboration — affichage hôte ; intelligence dans JARVIS Core.
class FunetGoalsAssistCard extends StatefulWidget {
  const FunetGoalsAssistCard({super.key});

  @override
  State<FunetGoalsAssistCard> createState() => _FunetGoalsAssistCardState();
}

class _FunetGoalsAssistCardState extends State<FunetGoalsAssistCard> {
  JarvisGoalsAssistResponse? _response;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uid = MockData.currentUser.id;
    final client = JarvisClient();
    // Seed a private demo goal with consent, then fetch suggestions.
    await client.goalsUpsert(
      userId: uid,
      title: 'Publier sur FUNET cette semaine',
      description: 'Objectif créateur — sous mon contrôle.',
      consentStore: true,
      steps: const [
        {'id': 's1', 'title': 'Choisir le sujet', 'done': true},
        {'id': 's2', 'title': 'Préparer le média', 'done': false},
        {'id': 's3', 'title': 'Publier', 'done': false},
      ],
    );
    final suggest = await client.goalsSuggest(userId: uid);
    if (!mounted) return;
    setState(() {
      _response = suggest;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(14, 4, 14, 8),
        child: SizedBox(height: 48, child: Center(child: FunetLoader())),
      );
    }
    final data = _response;
    if (data == null || !data.success) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: FunetSurfaces.pearlFill,
          borderRadius: FunetRadius.cardBorder,
          border: Border.all(color: FunetSurfaces.pearlBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  FunetIcon(
                    FunetSymbols.autoAwesome,
                    size: 18,
                    color: FunetColorRoles.brandAccent,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Objectifs JARVIS',
                    style: FunetTypography.labelMedium(
                      color: FunetColorRoles.secondaryText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(data.message, style: FunetTypography.bodySmall()),
              if (data.suggestions.isNotEmpty) ...[
                const SizedBox(height: 8),
                for (final s in data.suggestions.take(3))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '· $s',
                      style: FunetTypography.labelMedium(),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
