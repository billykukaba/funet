import 'package:flutter/material.dart';

/// Identifiant catalogue des thèmes conversationnels animés FUNET.
enum FunetChatThemeId {
  premiumAbstract,
  abyssFlow,
  silkAurora,
  glassMist,
  cyanEther,
  champagneSilk,
}

/// Style de bulle dérivé du thème actif (translucidité préservée).
@immutable
class FunetChatBubbleStyle {
  const FunetChatBubbleStyle({
    required this.sentFill,
    required this.receivedFill,
    required this.sentBorder,
    required this.receivedBorder,
    required this.sentText,
    required this.receivedText,
    required this.atmosphere,
    required this.backdropLuminance,
  });

  final Color sentFill;
  final Color receivedFill;
  final Color sentBorder;
  final Color receivedBorder;
  final Color sentText;
  final Color receivedText;
  final List<Color> atmosphere;
  final double backdropLuminance;
}

/// Thème conversationnel — rendu animé + palette bulles.
@immutable
class FunetChatTheme {
  const FunetChatTheme({
    required this.id,
    required this.name,
    required this.tagline,
    required this.previewColors,
    required this.bubble,
    required this.accent,
    required this.isDark,
  });

  final FunetChatThemeId id;
  final String name;
  final String tagline;
  final List<Color> previewColors;
  final FunetChatBubbleStyle bubble;
  final Color accent;
  final bool isDark;

  static const catalog = <FunetChatTheme>[
    FunetChatTheme(
      id: FunetChatThemeId.premiumAbstract,
      name: 'Premium Mist',
      tagline: 'Brume claire · accent bleu doux',
      previewColors: [
        Color(0xFFF4F7FB),
        Color(0xFFD8E6F5),
        Color(0xFFA8C8E8),
        Color(0xFFE8F0F8),
      ],
      accent: Color(0xFF2A87CE),
      isDark: false,
      bubble: FunetChatBubbleStyle(
        // Translucide — jamais opaque : le fond doit respirer à travers.
        sentFill: Color(0x722A87CE),
        receivedFill: Color(0x66FFFFFF),
        sentBorder: Color(0x552A87CE),
        receivedBorder: Color(0x28000000),
        sentText: Color(0xFFFFFFFF),
        receivedText: Color(0xFF111827),
        atmosphere: [
          Color(0x55FFFFFF),
          Color(0x48B8D4F0),
          Color(0x482A87CE),
          Color(0x55E8F2FA),
        ],
        backdropLuminance: 0.82,
      ),
    ),
    FunetChatTheme(
      id: FunetChatThemeId.abyssFlow,
      name: 'Abyss Flow',
      tagline: 'Vagues liquides · bleu profond · violet',
      previewColors: [
        Color(0xFF050818),
        Color(0xFF1A1A6E),
        Color(0xFF5B2C9D),
        Color(0xFFC44B9A),
      ],
      accent: Color(0xFF8B6CFF),
      isDark: true,
      bubble: FunetChatBubbleStyle(
        sentFill: Color(0x6600A3FF),
        receivedFill: Color(0x4DFFFFFF),
        sentBorder: Color(0x6680C8FF),
        receivedBorder: Color(0x55FFFFFF),
        sentText: Color(0xFFF8FBFF),
        receivedText: Color(0xFFF5F7FA),
        atmosphere: [
          Color(0x5500D4FF),
          Color(0x668B6CFF),
          Color(0x55C44B9A),
          Color(0x5500A3FF),
        ],
        backdropLuminance: 0.08,
      ),
    ),
    FunetChatTheme(
      id: FunetChatThemeId.silkAurora,
      name: 'Silk Aurora',
      tagline: 'Soie lavande · lumière nacrée',
      previewColors: [
        Color(0xFFF6F2FA),
        Color(0xFFD8C8E8),
        Color(0xFFB8A8D8),
        Color(0xFFE8E0F5),
      ],
      accent: Color(0xFF9B7EC8),
      isDark: false,
      bubble: FunetChatBubbleStyle(
        sentFill: Color(0x6B7B5CC8),
        receivedFill: Color(0x66FFFFFF),
        sentBorder: Color(0x559B7EC8),
        receivedBorder: Color(0x33000000),
        sentText: Color(0xFFF8F6FF),
        receivedText: Color(0xFF1A1428),
        atmosphere: [
          Color(0x55FFFFFF),
          Color(0x48D8C8F0),
          Color(0x48B8A0E0),
          Color(0x55F0E8FF),
        ],
        backdropLuminance: 0.72,
      ),
    ),
    FunetChatTheme(
      id: FunetChatThemeId.glassMist,
      name: 'Glass Mist',
      tagline: 'Verre givré · brume argentée',
      previewColors: [
        Color(0xFFE8ECF4),
        Color(0xFFC8D0E0),
        Color(0xFFA8B0C8),
        Color(0xFFD8DCE8),
      ],
      accent: Color(0xFF7A8AB0),
      isDark: false,
      bubble: FunetChatBubbleStyle(
        sentFill: Color(0x667080A8),
        receivedFill: Color(0x70FFFFFF),
        sentBorder: Color(0x557080A8),
        receivedBorder: Color(0x2A000000),
        sentText: Color(0xFFF5F7FC),
        receivedText: Color(0xFF141820),
        atmosphere: [
          Color(0x55FFFFFF),
          Color(0x40C0C8E0),
          Color(0x40A0A8C8),
          Color(0x55E8ECF4),
        ],
        backdropLuminance: 0.68,
      ),
    ),
    FunetChatTheme(
      id: FunetChatThemeId.cyanEther,
      name: 'Cyan Ether',
      tagline: 'Rubans cyan · ether lumineux',
      previewColors: [
        Color(0xFFF4F8FC),
        Color(0xFFB8DCF0),
        Color(0xFF60C8E8),
        Color(0xFFE0F4FC),
      ],
      accent: Color(0xFF3AAAD0),
      isDark: false,
      bubble: FunetChatBubbleStyle(
        sentFill: Color(0x6620A0D0),
        receivedFill: Color(0x66FFFFFF),
        sentBorder: Color(0x5540B8E0),
        receivedBorder: Color(0x2A000000),
        sentText: Color(0xFFF5FBFF),
        receivedText: Color(0xFF0C1820),
        atmosphere: [
          Color(0x55FFFFFF),
          Color(0x4880D0F0),
          Color(0x4840C0E8),
          Color(0x55E8F8FC),
        ],
        backdropLuminance: 0.78,
      ),
    ),
    FunetChatTheme(
      id: FunetChatThemeId.champagneSilk,
      name: 'Champagne Silk',
      tagline: 'Soie champagne · luxe discret',
      previewColors: [
        Color(0xFFFAF6F0),
        Color(0xFFE8DCC8),
        Color(0xFFD4C4A8),
        Color(0xFFF5EDE0),
      ],
      accent: Color(0xFFC4A878),
      isDark: false,
      bubble: FunetChatBubbleStyle(
        sentFill: Color(0x66B89860),
        receivedFill: Color(0x70FFFFFF),
        sentBorder: Color(0x55C4A878),
        receivedBorder: Color(0x2A000000),
        sentText: Color(0xFFFFFBF5),
        receivedText: Color(0xFF1C1610),
        atmosphere: [
          Color(0x55FFFFFF),
          Color(0x48E8D8B8),
          Color(0x48D0B888),
          Color(0x55F8F0E4),
        ],
        backdropLuminance: 0.80,
      ),
    ),
  ];

  static FunetChatTheme byId(FunetChatThemeId id) =>
      catalog.firstWhere((t) => t.id == id, orElse: () => catalog.first);

  static FunetChatThemeId? parseId(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final t in FunetChatThemeId.values) {
      if (t.name == raw) return t;
    }
    return null;
  }
}
