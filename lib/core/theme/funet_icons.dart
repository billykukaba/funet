import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/widgets/funet_selected_icon_ring.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Standard FUNET icon sizes — Material Symbols Rounded.
abstract final class FunetIconSizes {
  static const double normal = 24;
  static const double active = 26;
  static const double nav = 24;
  static const double compact = 20;
  static const double large = 28;
  static const double subFeature = 28;
}

/// Material Symbols Rounded — centralized icon tokens for FUNET.
///
/// Chaîne : `FunetSymbols` → `FunetIcon` → UI.
/// Préférer ces tokens aux `Icons.*` bruts dans les zones brandées.
abstract final class FunetSymbols {
  // Navigation principale
  static const home = Symbols.home_rounded;
  static const flow = Symbols.play_circle_rounded;
  /// Découvrir — exploration mondiale.
  static const discover = Symbols.public_rounded;
  static const chat = Symbols.chat_bubble_rounded;
  /// Fusion — hub / connexion collective (pas un téléphone).
  static const fusion = Symbols.hub_rounded;
  static const me = Symbols.person_rounded;

  // Home
  static const search = Symbols.search_rounded;
  static const notifications = Symbols.notifications_rounded;
  static const notificationsActive = Symbols.notifications_active_rounded;
  static const notificationsOff = Symbols.notifications_off_rounded;
  static const explore = Symbols.explore_rounded;
  static const publicGlobe = Symbols.public_rounded;
  static const leaderboard = Symbols.leaderboard_rounded;
  static const personAdd = Symbols.person_add_rounded;
  static const storefront = Symbols.storefront_rounded;
  static const addCircle = Symbols.add_circle_rounded;
  static const groups = Symbols.groups_rounded;
  static const add = Symbols.add_rounded;

  // Flow / reactions
  static const favorite = Symbols.favorite_rounded;
  static const favoriteBorder = Symbols.favorite_border_rounded;
  static const comment = Symbols.mode_comment_rounded;
  static const visibility = Symbols.visibility_rounded;
  static const visibilityOff = Symbols.visibility_off_rounded;
  static const share = Symbols.share_rounded;
  static const moreVert = Symbols.more_vert_rounded;
  static const moreHoriz = Symbols.more_horiz_rounded;
  static const videocam = Symbols.videocam_rounded;
  static const videocamOff = Symbols.videocam_off_rounded;
  static const playCircle = Symbols.play_circle_rounded;
  static const tune = Symbols.tune_rounded;
  static const autoAwesome = Symbols.auto_awesome_rounded;
  static const live = Symbols.videocam_rounded;

  // Chat
  static const editSquare = Symbols.edit_square_rounded;
  static const edit = Symbols.edit_rounded;
  static const call = Symbols.call_rounded;
  static const callEnd = Symbols.call_end_rounded;
  /// Avion papier officiel (Material Icons) — unique source d’envoi FUNET.
  /// Ne pas utiliser Symbols.send (glyph différent / ancien).
  static const send = Icons.send_rounded;
  /// Alias explicite — toujours identique à [send].
  static const sendPlane = Icons.send_rounded;
  static const attachFile = Symbols.attach_file_rounded;
  static const mic = Symbols.mic_rounded;
  static const micNone = Symbols.mic_none_rounded;
  static const micOff = Symbols.mic_off_rounded;
  static const settings = Symbols.settings_rounded;
  static const chatBubble = Symbols.chat_bubble_rounded;
  static const forum = Symbols.forum_rounded;

  // Me / profile
  static const gridView = Symbols.grid_view_rounded;
  static const bookmark = Symbols.bookmark_rounded;
  static const group = Symbols.group_rounded;
  static const person = Symbols.person_rounded;
  static const accountCircle = Symbols.account_circle_rounded;
  static const badge = Symbols.badge_rounded;
  static const people = Symbols.people_rounded;
  static const history = Symbols.history_rounded;
  static const message = Symbols.message_rounded;

  // Jarvis
  static const graphicEq = Symbols.graphic_eq_rounded;
  static const progressActivity = Symbols.progress_activity_rounded;
  static const autorenew = Symbols.autorenew_rounded;
  static const volumeUp = Symbols.volume_up_rounded;
  static const volumeOff = Symbols.volume_off_rounded;
  static const musicNote = Symbols.music_note_rounded;
  static const replay = Symbols.replay_rounded;
  static const animation = Symbols.animation_rounded;
  static const copy = Symbols.content_copy_rounded;
  static const thumbUp = Symbols.thumb_up_rounded;
  static const thumbDown = Symbols.thumb_down_rounded;
  static const refresh = Symbols.refresh_rounded;
  static const stop = Symbols.stop_rounded;
  static const pause = Symbols.pause_rounded;
  static const cloudOff = Symbols.cloud_off_rounded;
  static const wifiOff = Symbols.wifi_off_rounded;
  static const error = Symbols.error_rounded;

  // Fusion extras
  static const hub = Symbols.groups_rounded;
  static const recordVoiceOver = Symbols.record_voice_over_rounded;
  static const adminPanel = Symbols.admin_panel_settings_rounded;

  // Publish / content
  static const photo = Symbols.photo_rounded;
  static const image = Symbols.image_rounded;
  static const textFields = Symbols.text_fields_rounded;
  static const event = Symbols.event_rounded;
  static const autoStories = Symbols.auto_stories_rounded;
  static const sensors = Symbols.sensors_rounded;
  static const celebration = Symbols.celebration_rounded;
  static const emojiEvents = Symbols.emoji_events_rounded;

  // Settings / misc
  static const dynamicFeed = Symbols.dynamic_feed_rounded;
  static const wallpaper = Symbols.wallpaper_rounded;
  static const colorLens = Symbols.palette_rounded;
  static const palette = Symbols.palette_rounded;
  static const lock = Symbols.lock_rounded;
  static const shield = Symbols.shield_rounded;
  static const workspacePremium = Symbols.workspace_premium_rounded;
  static const star = Symbols.star_rounded;
  static const starBorder = Symbols.star_border_rounded;
  static const download = Symbols.download_rounded;
  static const storage = Symbols.database_rounded;
  static const delete = Symbols.delete_rounded;
  static const link = Symbols.link_rounded;
  static const language = Symbols.language_rounded;
  static const accessibility = Symbols.accessibility_new_rounded;
  static const help = Symbols.help_rounded;
  static const monetization = Symbols.paid_rounded;
  static const backup = Symbols.backup_rounded;
  static const markEmailRead = Symbols.mark_email_read_rounded;
  static const highQuality = Symbols.high_quality_rounded;
  static const playArrow = Symbols.play_arrow_rounded;
  static const dataSaver = Symbols.data_saver_on_rounded;

  // Auth / forms
  static const alternateEmail = Symbols.alternate_email_rounded;
  static const mail = Symbols.mail_rounded;
  static const locationCity = Symbols.location_city_rounded;
  static const locationOn = Symbols.location_on_rounded;
  static const mood = Symbols.mood_rounded;
  static const cameraAlt = Symbols.photo_camera_rounded;
  static const schedule = Symbols.schedule_rounded;

  // Navigation chrome
  static const arrowBack = Symbols.arrow_back_ios_new_rounded;
  static const chevronRight = Symbols.chevron_right_rounded;
  static const chevronUp = Symbols.keyboard_arrow_up_rounded;
  static const chevronDown = Symbols.keyboard_arrow_down_rounded;
  static const close = Symbols.close_rounded;
  static const check = Symbols.check_rounded;
  static const checkCircle = Symbols.check_circle_rounded;
  static const radioChecked = Symbols.radio_button_checked_rounded;
  static const radioUnchecked = Symbols.radio_button_unchecked_rounded;
  static const brokenImage = Symbols.broken_image_rounded;
  static const upload = Symbols.upload_rounded;
  static const info = Symbols.info_rounded;
  static const block = Symbols.block_rounded;
  static const report = Symbols.flag_rounded;
  /// Alias JARVIS — glyph assistant (pas un second système).
  static const jarvis = Symbols.auto_awesome_rounded;
  static const pushPin = Symbols.push_pin_rounded;
}

/// Material Symbols icon with FUNET defaults — thin outline, rounded, M3 style.
class FunetIcon extends StatelessWidget {
  const FunetIcon(
    this.symbol, {
    super.key,
    this.filled = false,
    this.selected = false,
    this.size,
    this.color,
    this.weight = 500,
    this.semanticLabel,
  });

  final IconData symbol;
  final bool filled;
  final bool selected;
  final double? size;
  final Color? color;
  final double weight;
  final String? semanticLabel;

  Color _resolveColor(BuildContext context) {
    if (color != null) return color!;
    if (selected) return FunetColorRoles.activeIndicator;
    return Theme.of(context).colorScheme.onSurface.withOpacity(0.72);
  }

  @override
  Widget build(BuildContext context) {
    // Icons.send_rounded n’est pas un Material Symbol : Icon simple.
    if (symbol == FunetSymbols.send || symbol == FunetSymbols.sendPlane) {
      return AnimatedScale(
        scale: selected ? 1.04 : 1,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: Icon(
          symbol,
          size: size ??
              (selected ? FunetIconSizes.active : FunetIconSizes.normal),
          color: _resolveColor(context),
          semanticLabel: semanticLabel,
        ),
      );
    }

    return AnimatedScale(
      scale: selected ? 1.04 : 1,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      child: VariedIcon.varied(
        symbol,
        fill: filled ? 1 : 0,
        weight: weight,
        size:
            size ?? (selected ? FunetIconSizes.active : FunetIconSizes.normal),
        color: _resolveColor(context),
        semanticLabel: semanticLabel,
      ),
    );
  }
}

/// Bottom navigation destination with outline/filled Material Symbols.
NavigationDestination funetNavDestination({
  required IconData symbol,
  required String label,
  bool materialIcon = false,
}) {
  return NavigationDestination(
    icon: materialIcon
        ? Icon(symbol, size: FunetIconSizes.nav)
        : FunetIcon(symbol, weight: 500),
    selectedIcon: _NavSelectedIcon(
      child: materialIcon
          ? Icon(
              symbol,
              size: FunetIconSizes.active + 2,
              color: FunetColorRoles.activeIndicator,
            )
          : FunetIcon(
              symbol,
              filled: true,
              selected: true,
              weight: 600,
              size: FunetIconSizes.active + 2,
            ),
    ),
    label: label,
  );
}

class _NavSelectedIcon extends StatelessWidget {
  const _NavSelectedIcon({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FunetSelectedIconRing(child: child);
  }
}
