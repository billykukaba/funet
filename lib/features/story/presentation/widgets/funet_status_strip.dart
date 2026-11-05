import 'package:flutter/material.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/story/status_state_repository.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_section_chrome.dart';
import 'package:funet/features/chat/presentation/widgets/funet_chat_status_strip.dart';
import 'package:funet/features/home/presentation/widgets/home_explore_layout.dart';
import 'package:funet/features/publish/models/publish_type.dart';
import 'package:funet/features/publish/presentation/publish_create_page.dart';
import 'package:funet/features/publish/presentation/publish_hub_page.dart';
import 'package:funet/features/story/presentation/story_viewer_page.dart';
import 'package:funet/omni/agents/chat/chat_status_counter.dart';

/// Rangée Statuts / Stories — même source que [StatusStateRepository].
class FunetStatusStrip extends StatelessWidget {
  const FunetStatusStrip({super.key});

  /// Ensemble / ordre affiché dans la rangée (et le lecteur).
  static List<UserProfile> statusUsers() => StatusStateRepository.statusUsers();

  @override
  Widget build(BuildContext context) {
    final maxWidth =
        HomeExploreLayout.maxFeedWidth(MediaQuery.sizeOf(context).width);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedBuilder(
              animation: StatusStateRepository.instance,
              builder: (context, _) {
                final count = ChatStatusCounter.statusCount;
                final label = ChatStatusCounter.display;
                return FunetSectionHeader(
                  title: 'Statuts',
                  trailing: count > 0 && label.isNotEmpty
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: FunetColorRoles.unreadDot,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : null,
                );
              },
            ),
            const _StatusStrip(),
          ],
        ),
      ),
    );
  }
}

class _StatusStrip extends StatelessWidget {
  const _StatusStrip();

  static ImageProvider _currentUserAvatar(String fallbackUrl) {
    final store = FunetCurrentUserStore.instance;
    final bytes = store.localAvatarBytes;
    if (bytes != null && bytes.isNotEmpty) return MemoryImage(bytes);
    final url = store.hasProfilePicture ? store.profilePictureUrl : fallbackUrl;
    return NetworkImage(url);
  }

  static void _openStatus(BuildContext context, int index) {
    final stories = StatusStateRepository.instance.stories;
    if (stories.isEmpty) return;
    StoryViewerPage.open(
      context,
      stories: stories,
      initialIndex: index.clamp(0, stories.length - 1),
      onStoryViewed: (story) {
        StatusStateRepository.instance.markViewed(story.id);
      },
    );
  }

  static void _createStatus(BuildContext context) {
    // Le compositeur Story ferme deux routes à la publication
    // (hub + création) : on reproduit la pile du hub Publier.
    PublishHubPage.open(context);
    PublishCreatePage.open(context, PublishType.story);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        StatusStateRepository.instance,
        FunetCurrentUserStore.instance,
      ]),
      builder: (context, _) {
        final entries = StatusStateRepository.instance.entries;
        final presence = {
          for (final user in StatusStateRepository.statusUsers())
            'status-${user.id}': user.online,
        };

        final items = [
          for (final entry in entries)
            FunetChatStatusItem(
              id: entry.id,
              name: entry.isMine
                  ? 'Votre statut'
                  : entry.author.split(' ').first,
              avatar: entry.isMine
                  ? _currentUserAvatar(entry.avatarUrl)
                  : NetworkImage(entry.avatarUrl),
              isYourStatus: entry.isMine,
              isOnline: !entry.isMine && (presence[entry.id] ?? false),
              hasStatus: entry.isMine || !entry.expired,
              hasUnreadStatus: entry.isUnread,
            ),
        ];

        return FunetChatStatusStrip(
          items: items,
          onStatusTap: (item) {
            final index = entries.indexWhere((e) => e.id == item.id);
            if (index >= 0) _openStatus(context, index);
          },
          onCreateStatus: () => _createStatus(context),
        );
      },
    );
  }
}
