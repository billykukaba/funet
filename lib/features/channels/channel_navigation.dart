import 'package:flutter/material.dart';
import 'package:funet/core/channels/funet_channel.dart';
import 'package:funet/core/channels/funet_channel_repository.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/features/channels/presentation/channel_profile_page.dart';
import 'package:funet/features/channels/presentation/create_channel_page.dart';
import 'package:funet/features/channels/presentation/edit_channel_page.dart';
import 'package:funet/features/channels/presentation/manage_channel_page.dart';
import 'package:funet/features/channels/presentation/my_channels_page.dart';

/// Navigation Chaînes — réutilise [openFunetFullscreen], pas de route globale.
abstract final class ChannelNavigation {
  static void openMyChannels(BuildContext context) {
    openFunetFullscreen(context, const MyChannelsPage());
  }

  static Future<FunetChannel?> openCreate(BuildContext context) {
    return Navigator.of(context).push<FunetChannel>(
      FunetFullscreenRoute(page: const CreateChannelPage()),
    );
  }

  static void openProfile(BuildContext context, FunetChannel channel) {
    openFunetFullscreen(context, ChannelProfilePage(channelId: channel.id));
  }

  static void openProfileById(BuildContext context, String channelId) {
    openFunetFullscreen(context, ChannelProfilePage(channelId: channelId));
  }

  /// Espace de gestion — distinct du profil public.
  ///
  /// Ouvre toujours [ManageChannelPage] ; le refus non-propriétaire est
  /// appliqué dans la page (et dans [LocalFunetChannelRepository.update]).
  static void openManage(BuildContext context, FunetChannel channel) {
    openFunetFullscreen(context, ManageChannelPage(channelId: channel.id));
  }

  static void openManageById(BuildContext context, String channelId) {
    openFunetFullscreen(context, ManageChannelPage(channelId: channelId));
  }

  /// true si l’acteur courant possède la Chaîne (identité mock locale).
  static bool canCurrentUserManage(String channelId) {
    final channel = LocalFunetChannelRepository.instance.getById(channelId);
    if (channel == null) return false;
    return channel.isOwnedBy(FunetCurrentUserStore.instance.user.id);
  }

  static Future<FunetChannel?> openEdit(
    BuildContext context,
    FunetChannel channel,
  ) {
    return Navigator.of(context).push<FunetChannel>(
      FunetFullscreenRoute(page: EditChannelPage(channelId: channel.id)),
    );
  }
}
