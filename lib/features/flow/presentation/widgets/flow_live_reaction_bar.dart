import 'package:flutter/material.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/widgets/home_reaction_cluster.dart';

/// Bottom reaction row — live streams only.
class FlowLiveReactionBar extends StatelessWidget {
  const FlowLiveReactionBar({
    super.key,
    required this.actions,
  });

  final List<ReactionAction> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
      child: HomeReactionCluster(
        actions: actions,
        axis: Axis.horizontal,
        buttonSize: 44,
        spacing: 18,
        iconColor: Colors.white,
      ),
    );
  }
}
