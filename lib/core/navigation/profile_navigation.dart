import 'package:flutter/material.dart';
import 'package:funet/core/data/abonner_mock_data.dart';
import 'package:funet/core/data/profile_mock_data.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/features/channels/channel_navigation.dart';
import 'package:funet/features/profile/presentation/user_profile_page.dart';

abstract final class ProfileNavigation {
  static void openUser(BuildContext context, UserProfile user) {
    UserProfilePage.open(context, user);
  }

  static void openUsername(BuildContext context, String username) {
    final user = ProfileMockData.userForUsername(username);
    if (user != null) {
      openUser(context, user);
      return;
    }
    openUser(
      context,
      ProfileMockData.userForRanking(
        RankingEntry(
          name: username,
          country: '—',
          likes: 0,
          rank: 0,
          avatarUrl: 'https://picsum.photos/seed/$username/200',
        ),
      ),
    );
  }

  static void openRanking(BuildContext context, RankingEntry entry) {
    openUser(context, ProfileMockData.userForRanking(entry));
  }

  static void openPublication(BuildContext context, Publication publication) {
    if (publication.isChannelAuthor) {
      final channelId = publication.channelId?.trim();
      if (channelId != null && channelId.isNotEmpty) {
        ChannelNavigation.openProfileById(context, channelId);
        return;
      }
    }
    openUser(context, ProfileMockData.userForPublication(publication));
  }

  static void openSuggested(BuildContext context, SuggestedUser user) {
    openUsername(context, user.username);
  }
}
