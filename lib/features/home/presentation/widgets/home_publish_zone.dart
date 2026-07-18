import 'package:flutter/material.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/publish/presentation/publish_hub_page.dart';

/// Zone principale pour créer une publication sous les stories.
class HomePublishZone extends StatelessWidget {
  const HomePublishZone({super.key});

  @override
  Widget build(BuildContext context) {
    final user = MockData.currentUser;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Material(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => PublishHubPage.open(context),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(user.profilePicture),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Quoi de neuf, ${user.displayName} ?',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.55),
                      fontSize: 14,
                    ),
                  ),
                ),
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: FunetColors.cyan.withOpacity(0.14),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: FunetColors.cyan.withOpacity(0.35),
                    ),
                  ),
                  child: const FunetIcon(
                    FunetSymbols.add,
                    size: 20,
                    color: FunetColors.cyan,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
