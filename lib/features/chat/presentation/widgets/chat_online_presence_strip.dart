import 'package:flutter/material.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/store/presentation/funet_payments_hub_page.dart';
import 'package:funet/features/story/presentation/widgets/funet_status_strip.dart';

/// Haut de Chat : mode de messagerie, puis Statuts / Stories.
class ChatOnlinePresenceStrip extends StatefulWidget {
  const ChatOnlinePresenceStrip({super.key});

  @override
  State<ChatOnlinePresenceStrip> createState() =>
      _ChatOnlinePresenceStripState();
}

class _ChatOnlinePresenceStripState extends State<ChatOnlinePresenceStrip> {
  MessagingPrivacyMode get _mode => LocalMessagingSettingsRepository.instance
      .get(MockData.currentUser.id)
      .mode;

  Future<void> _changeMode() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const FunetMessagingModePage()),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 400;

    final secureMode = _mode == MessagingPrivacyMode.secure;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding:
              EdgeInsets.fromLTRB(compact ? 10 : 14, 4, compact ? 6 : 10, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  secureMode ? 'Messagerie sécurisée' : 'Messagerie publique',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                    color: FunetColorRoles.tertiaryText,
                  ),
                ),
              ),
              TextButton(
                onPressed: _changeMode,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: FunetColorRoles.secondaryText,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FunetIcon(
                      secureMode ? FunetSymbols.lock : FunetSymbols.publicGlobe,
                      size: 14,
                      color: FunetColorRoles.neutralIcon,
                    ),
                    const SizedBox(width: 4),
                    const Text('Mode', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const FunetStatusStrip(),
      ],
    );
  }
}
