import 'package:funet/core/models/chat_message.dart';

abstract final class ChatMockData {
  static List<ChatMessage> threadFor(String userId) {
    switch (userId) {
      case 'c1':
        return _skyRiftThread;
      case 'c2':
        return _oceanRaeThread;
      default:
        return _defaultThread;
    }
  }

  static final _skyRiftThread = [
    ChatMessage(
      id: 'm1',
      text: 'Salut ! Tu regardes le live Fusion ce soir ?',
      isMine: false,
      sentAt: DateTime(2026, 5, 18, 14, 12),
    ),
    ChatMessage(
      id: 'm2',
      text: 'Oui 🔥 Je passe après Flow.',
      isMine: true,
      sentAt: DateTime(2026, 5, 18, 14, 14),
    ),
    ChatMessage(
      id: 'm3',
      text: 'Parfait. On teste le nouveau chat FUNET aussi.',
      isMine: false,
      sentAt: DateTime(2026, 5, 18, 14, 16),
    ),
    ChatMessage(
      id: 'm4',
      text: 'L’UI est clean. J’adore le cyan néon.',
      isMine: true,
      sentAt: DateTime(2026, 5, 18, 14, 18),
    ),
  ];

  static final _oceanRaeThread = [
    ChatMessage(
      id: 'm1',
      text: 'Hey NovaPulse — tu es dispo pour un voice room ?',
      isMine: false,
      sentAt: DateTime(2026, 5, 18, 11, 5),
    ),
    ChatMessage(
      id: 'm2',
      text: 'Dans 20 minutes, je finis un edit.',
      isMine: true,
      sentAt: DateTime(2026, 5, 18, 11, 8),
    ),
    ChatMessage(
      id: 'm3',
      text: 'Cool. Je t’envoie le lien Discovert.',
      isMine: false,
      sentAt: DateTime(2026, 5, 18, 11, 10),
    ),
  ];

  static final _defaultThread = [
    ChatMessage(
      id: 'm1',
      text: 'Bienvenue sur FUNET messaging ✨',
      isMine: false,
      sentAt: DateTime(2026, 5, 18, 9, 0),
    ),
  ];
}
