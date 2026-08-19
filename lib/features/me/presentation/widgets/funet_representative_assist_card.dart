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

/// Carte AI Representative — affichage hôte ; décisions dans JARVIS Core.
class FunetRepresentativeAssistCard extends StatefulWidget {
  const FunetRepresentativeAssistCard({super.key});

  @override
  State<FunetRepresentativeAssistCard> createState() =>
      _FunetRepresentativeAssistCardState();
}

class _FunetRepresentativeAssistCardState
    extends State<FunetRepresentativeAssistCard> {
  JarvisRepresentativeAssistResponse? _response;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uid = MockData.currentUser.id;
    final client = JarvisClient();
    await client.representativeGrant(
      userId: uid,
      permissionKey: 'draft_reply',
      level: 'propose',
      consentStore: true,
    );
    final propose = await client.representativePropose(
      userId: uid,
      permissionKey: 'draft_reply',
      title: 'Préparer une réponse',
      description: 'Proposition sous votre contrôle.',
      surface: 'me',
    );
    if (!mounted) return;
    setState(() {
      _response = propose;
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
                  const FunetIcon(
                    FunetSymbols.person,
                    size: 18,
                    color: FunetColorRoles.brandAccent,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Représentant JARVIS',
                    style: FunetTypography.labelMedium(
                      color: FunetColorRoles.secondaryText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(data.message, style: FunetTypography.bodySmall()),
              if (data.explain.isNotEmpty) ...[
                const SizedBox(height: 8),
                for (final e in data.explain.take(2))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '· $e',
                      style: FunetTypography.labelMedium(),
                    ),
                  ),
              ],
              if (data.requiresConfirmation) ...[
                const SizedBox(height: 4),
                Text(
                  'Confirmation requise — vous restez maître.',
                  style: FunetTypography.labelSmall(
                    color: FunetColorRoles.secondaryText,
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
