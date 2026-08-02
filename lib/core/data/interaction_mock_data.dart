import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_icons.dart';

class InteractionUser {
  const InteractionUser({
    required this.username,
    required this.avatarUrl,
  });

  final String username;
  final String avatarUrl;
}

class InteractionComment {
  const InteractionComment({
    required this.id,
    required this.author,
    required this.avatarUrl,
    required this.text,
    required this.isMine,
    this.isVoice = false,
    this.voiceDuration = Duration.zero,
  });

  final String id;
  final String author;
  final String avatarUrl;
  final String text;
  final bool isMine;
  final bool isVoice;
  final Duration voiceDuration;
}

class InteractionSearchResult {
  const InteractionSearchResult({
    required this.title,
    required this.subtitle,
    required this.typeLabel,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String typeLabel;
  final IconData icon;
}

abstract final class InteractionMockData {
  static final _avatars = List.generate(
    8,
    (i) => 'https://picsum.photos/seed/funet-user-$i/200',
  );

  static List<InteractionUser> likersFor(String contentId) {
    return List.generate(6, (i) {
      return InteractionUser(
        username: _likerNames[i % _likerNames.length],
        avatarUrl: _avatars[i % _avatars.length],
      );
    });
  }

  static List<InteractionUser> sharersFor(String contentId) {
    return List.generate(4, (i) {
      return InteractionUser(
        username: _sharerNames[i % _sharerNames.length],
        avatarUrl: _avatars[(i + 2) % _avatars.length],
      );
    });
  }

  static List<InteractionComment> commentsFor(String contentId) {
    return [
      InteractionComment(
        id: '$contentId-c1',
        author: 'Aiko Vibe',
        avatarUrl: _avatars[0],
        text: 'Incroyable 🔥',
        isMine: false,
      ),
      InteractionComment(
        id: '$contentId-c2',
        author: 'Billy Kukaba',
        avatarUrl: _avatars[1],
        text: 'Super publication, bravo pour le rythme.',
        isMine: false,
        isVoice: true,
        voiceDuration: const Duration(seconds: 18),
      ),
      InteractionComment(
        id: '$contentId-c3',
        author: 'Vous',
        avatarUrl: _avatars[2],
        text: 'Merci pour le soutien 💫',
        isMine: true,
      ),
    ];
  }

  static const _likerNames = [
    'Mila Craft',
    'SkyRift',
    'OceanRae',
    'Billy K.',
    'NovaPulse',
    'KaiZen',
  ];

  static const _sharerNames = [
    'Aiko Vibe',
    'LunaArc',
    'PixelNova',
    'EchoWave',
  ];

  static List<InteractionSearchResult> globalSearch(String query) {
    final q = query.trim().toLowerCase();
    const all = [
      InteractionSearchResult(
        title: 'Fusion keynote — en direct',
        subtitle: '@NovaPulse · Live',
        typeLabel: 'LIVE',
        icon: FunetSymbols.sensors,
      ),
      InteractionSearchResult(
        title: 'Street fashion from Lagos',
        subtitle: 'Mila Craft · Publication',
        typeLabel: 'Photo',
        icon: FunetSymbols.photo,
      ),
      InteractionSearchResult(
        title: 'Virality follows authenticity',
        subtitle: 'NovaPulse · FuText',
        typeLabel: 'FuText',
        icon: FunetSymbols.textFields,
      ),
      InteractionSearchResult(
        title: 'Fusion Global Keynote',
        subtitle: 'Luca Motion · Discovert',
        typeLabel: 'Discovert',
        icon: FunetSymbols.event,
      ),
      InteractionSearchResult(
        title: 'Billy K.',
        subtitle: 'Classement global #1',
        typeLabel: 'Créateur',
        icon: FunetSymbols.emojiEvents,
      ),
      InteractionSearchResult(
        title: 'SkyRift',
        subtitle: 'Chat · en ligne',
        typeLabel: 'Profil',
        icon: FunetSymbols.person,
      ),
      InteractionSearchResult(
        title: 'Publications tendance',
        subtitle: 'Explore',
        typeLabel: 'Explore',
        icon: FunetSymbols.explore,
      ),
    ];

    if (q.isEmpty) return all;
    return all
        .where(
          (r) =>
              r.title.toLowerCase().contains(q) ||
              r.subtitle.toLowerCase().contains(q) ||
              r.typeLabel.toLowerCase().contains(q),
        )
        .toList();
  }
}
