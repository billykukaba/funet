import 'package:flutter/material.dart';
import 'package:funet/core/data/live_mock_data.dart';
import 'package:funet/core/models/live_stream.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/widgets/funet_empty_state.dart';
import 'package:funet/features/flow/presentation/funet_fusion_live_session.dart';
import 'package:funet/features/flow/presentation/live_fusion_page.dart';
import 'package:funet/features/home/presentation/invitations/funet_invitations_page.dart';
import 'package:funet/features/flow/presentation/widgets/live_stream_card.dart';

/// LIVE sub-feature — scrollable feed + search (newest lives at top).
class LiveSubFeatureFeed extends StatefulWidget {
  const LiveSubFeatureFeed({super.key});

  @override
  State<LiveSubFeatureFeed> createState() => _LiveSubFeatureFeedState();
}

class _LiveSubFeatureFeedState extends State<LiveSubFeatureFeed> {
  final _searchController = TextEditingController();
  List<LiveStream> _results = LiveMockData.liveStreams;

  int get _liveInviteCount => LocalMessageInvitationRepository.instance
      .pendingFor('me')
      .where((invite) => invite.isFusionLive)
      .length;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _results = LiveMockData.search(value));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          onChanged: _onSearchChanged,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Rechercher un live, créateur, sujet…',
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.45)),
            prefixIcon: FunetIcon(
              FunetSymbols.search,
              color: FunetColorRoles.neutralIcon,
            ),
            filled: true,
            fillColor: FunetColorRoles.neutralSurface,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: Wrap(
            spacing: 4,
            alignment: WrapAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => openFunetFullscreen(
                  context,
                  const FunetInvitationsPage(
                    initialFilter: InvitationFilter.fusionLive,
                  ),
                ),
                icon: FunetIcon(
                  FunetSymbols.mail,
                  size: 18,
                  color: FunetColorRoles.neutralIcon,
                ),
                label: Text(
                  'Invitations${_liveInviteCount == 0 ? '' : ' ($_liveInviteCount)'}',
                  style: TextStyle(
                    color: FunetColorRoles.secondaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => LiveFusionPage.open(context),
                icon: FunetIcon(
                  FunetSymbols.groups,
                  size: 18,
                  color: FunetColorRoles.neutralIcon,
                ),
                label: Text(
                  'Fusion de Lives',
                  style: TextStyle(
                    color: FunetColorRoles.secondaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            'Un live déjà commencé devient Fusion Live seulement si l’hôte invite. '
            '${FunetFusionLiveSessions.minParticipants} à ${FunetFusionLiveSessions.maxParticipants} personnes, chacune depuis chez elle.',
            style: TextStyle(
              fontSize: 12,
              height: 1.3,
              color: FunetColorRoles.tertiaryText,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            _results.isEmpty
                ? 'Aucun live trouvé'
                : '${_results.length} live${_results.length > 1 ? 's' : ''} · récents en haut',
            style: TextStyle(
              fontSize: 12,
              color: FunetColorRoles.tertiaryText,
            ),
          ),
        ),
        Expanded(
          child: _results.isEmpty
              ? const FunetEmptyState.live(compact: true)
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: _results.length,
                  itemBuilder: (_, index) {
                    return LiveStreamCard(stream: _results[index]);
                  },
                ),
        ),
      ],
    );
  }
}
