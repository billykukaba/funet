import 'package:flutter/material.dart';
import 'package:funet/core/data/live_mock_data.dart';
import 'package:funet/core/models/live_stream.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/flow/presentation/live_fusion_page.dart';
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
              color: FunetColors.cyan.withOpacity(0.9),
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.06),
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
          child: TextButton.icon(
            onPressed: () => LiveFusionPage.open(context),
            icon: FunetIcon(
              FunetSymbols.groups,
              size: 18,
              color: FunetColors.cyan.withOpacity(0.95),
            ),
            label: Text(
              'Fusion de Lives',
              style: TextStyle(
                color: FunetColors.cyan.withOpacity(0.95),
                fontWeight: FontWeight.w700,
              ),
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
              color: FunetColors.cyan.withOpacity(0.85),
            ),
          ),
        ),
        Expanded(
          child: _results.isEmpty
              ? Center(
                  child: Text(
                    'Essayez un autre titre, créateur ou sujet.',
                    style: TextStyle(color: Colors.white.withOpacity(0.5)),
                  ),
                )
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
