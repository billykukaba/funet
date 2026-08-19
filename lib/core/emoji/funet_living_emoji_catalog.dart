import 'package:funet/core/emoji/funet_emoji_model.dart';

/// Catalogue emoji premium FUNET (Unicode vivant + slots Rive).
///
/// Les chemins `rivePath` sont optionnels : sans fichier `.riv`,
/// [FunetLivingEmoji] utilise le glyph animé.
abstract final class FunetLivingEmojiCatalog {
  static const List<FunetEmojiModel> all = [
    // —— Smileys ——
    FunetEmojiModel(
      id: '1',
      name: 'Souriant',
      glyph: '😀',
      rivePath: 'assets/rive/smile.riv',
      stateMachine: 'SmileAnim',
    ),
    FunetEmojiModel(
      id: '2',
      name: 'Choqué',
      glyph: '😮',
      rivePath: 'assets/rive/shocked.riv',
      stateMachine: 'ShockedAnim',
    ),
    FunetEmojiModel(
      id: '3',
      name: 'Timide',
      glyph: '😊',
      rivePath: 'assets/rive/shy.riv',
      stateMachine: 'ShyAnim',
    ),
    FunetEmojiModel(
      id: '4',
      name: 'Triste',
      glyph: '😢',
      rivePath: 'assets/rive/crying.riv',
      stateMachine: 'CryingAnim',
    ),
    FunetEmojiModel(
      id: '5',
      name: 'Étourdi',
      glyph: '😵',
      rivePath: 'assets/rive/dead.riv',
      stateMachine: 'DeadAnim',
    ),
    FunetEmojiModel(id: '6', name: 'Rire', glyph: '😂'),
    FunetEmojiModel(id: '7', name: 'Mort de rire', glyph: '🤣'),
    FunetEmojiModel(id: '8', name: 'Amoureux', glyph: '😍'),
    FunetEmojiModel(id: '9', name: 'Bisou', glyph: '😘'),
    FunetEmojiModel(id: '10', name: 'Cool', glyph: '😎'),
    FunetEmojiModel(id: '11', name: 'Pensif', glyph: '🤔'),
    FunetEmojiModel(id: '12', name: 'Clin d’œil', glyph: '😉'),
    FunetEmojiModel(id: '13', name: 'Langue', glyph: '😜'),
    FunetEmojiModel(id: '14', name: 'Ange', glyph: '😇'),
    FunetEmojiModel(id: '15', name: 'Diable', glyph: '😈'),
    FunetEmojiModel(id: '16', name: 'Colère', glyph: '😡'),
    FunetEmojiModel(id: '17', name: 'Pleurs', glyph: '😭'),
    FunetEmojiModel(id: '18', name: 'Sommeil', glyph: '😴'),
    FunetEmojiModel(id: '19', name: 'Bâillement', glyph: '🥱'),
    FunetEmojiModel(id: '20', name: 'Nerd', glyph: '🤓'),
    FunetEmojiModel(id: '21', name: 'Robot', glyph: '🤖'),
    FunetEmojiModel(id: '22', name: 'Alien', glyph: '👽'),
    FunetEmojiModel(id: '23', name: 'Fantôme', glyph: '👻'),
    FunetEmojiModel(id: '24', name: 'Citrouille', glyph: '🎃'),
    FunetEmojiModel(id: '25', name: 'Clown', glyph: '🤡'),
    // —— Gestes ——
    FunetEmojiModel(
      id: '26',
      name: 'Pouce',
      glyph: '👍',
      category: FunetEmojiCategory.gestures,
    ),
    FunetEmojiModel(
      id: '27',
      name: 'Down',
      glyph: '👎',
      category: FunetEmojiCategory.gestures,
    ),
    FunetEmojiModel(
      id: '28',
      name: 'Clap',
      glyph: '👏',
      category: FunetEmojiCategory.gestures,
    ),
    FunetEmojiModel(
      id: '29',
      name: 'Hands up',
      glyph: '🙌',
      category: FunetEmojiCategory.gestures,
    ),
    FunetEmojiModel(
      id: '30',
      name: 'Poing',
      glyph: '✊',
      category: FunetEmojiCategory.gestures,
    ),
    FunetEmojiModel(
      id: '31',
      name: 'Muscles',
      glyph: '💪',
      category: FunetEmojiCategory.gestures,
    ),
    FunetEmojiModel(
      id: '32',
      name: 'Prière',
      glyph: '🙏',
      category: FunetEmojiCategory.gestures,
    ),
    FunetEmojiModel(
      id: '33',
      name: 'OK',
      glyph: '👌',
      category: FunetEmojiCategory.gestures,
    ),
    FunetEmojiModel(
      id: '34',
      name: 'Peace',
      glyph: '✌️',
      category: FunetEmojiCategory.gestures,
    ),
    FunetEmojiModel(
      id: '35',
      name: 'Love you',
      glyph: '🤟',
      category: FunetEmojiCategory.gestures,
    ),
    FunetEmojiModel(
      id: '36',
      name: 'Point',
      glyph: '👉',
      category: FunetEmojiCategory.gestures,
    ),
    FunetEmojiModel(
      id: '37',
      name: 'Wave',
      glyph: '👋',
      category: FunetEmojiCategory.gestures,
    ),
    // —— Cœurs ——
    FunetEmojiModel(
      id: '38',
      name: 'Cœur',
      glyph: '❤️',
      category: FunetEmojiCategory.hearts,
    ),
    FunetEmojiModel(
      id: '39',
      name: 'Feu',
      glyph: '🔥',
      category: FunetEmojiCategory.hearts,
    ),
    FunetEmojiModel(
      id: '40',
      name: 'Étoile',
      glyph: '⭐',
      category: FunetEmojiCategory.hearts,
    ),
    FunetEmojiModel(
      id: '41',
      name: 'Étincelles',
      glyph: '✨',
      category: FunetEmojiCategory.celebration,
    ),
    FunetEmojiModel(
      id: '42',
      name: 'Fête',
      glyph: '🎉',
      category: FunetEmojiCategory.celebration,
    ),
    FunetEmojiModel(
      id: '43',
      name: 'Ballons',
      glyph: '🎈',
      category: FunetEmojiCategory.celebration,
    ),
    FunetEmojiModel(
      id: '44',
      name: 'Cadeau',
      glyph: '🎁',
      category: FunetEmojiCategory.celebration,
    ),
    FunetEmojiModel(
      id: '45',
      name: 'Trophée',
      glyph: '🏆',
      category: FunetEmojiCategory.celebration,
    ),
    FunetEmojiModel(
      id: '46',
      name: 'Médaille',
      glyph: '🏅',
      category: FunetEmojiCategory.celebration,
    ),
    // —— Animaux ——
    FunetEmojiModel(
      id: '47',
      name: 'Chat',
      glyph: '🐱',
      category: FunetEmojiCategory.animals,
    ),
    FunetEmojiModel(
      id: '48',
      name: 'Chien',
      glyph: '🐶',
      category: FunetEmojiCategory.animals,
    ),
    FunetEmojiModel(
      id: '49',
      name: 'Panda',
      glyph: '🐼',
      category: FunetEmojiCategory.animals,
    ),
    FunetEmojiModel(
      id: '50',
      name: 'Lion',
      glyph: '🦁',
      category: FunetEmojiCategory.animals,
    ),
    FunetEmojiModel(
      id: '51',
      name: 'Renard',
      glyph: '🦊',
      category: FunetEmojiCategory.animals,
    ),
    FunetEmojiModel(
      id: '52',
      name: 'Licorne',
      glyph: '🦄',
      category: FunetEmojiCategory.animals,
    ),
    // —— Food ——
    FunetEmojiModel(
      id: '53',
      name: 'Pizza',
      glyph: '🍕',
      category: FunetEmojiCategory.food,
    ),
    FunetEmojiModel(
      id: '54',
      name: 'Café',
      glyph: '☕',
      category: FunetEmojiCategory.food,
    ),
    FunetEmojiModel(
      id: '55',
      name: 'Gâteau',
      glyph: '🎂',
      category: FunetEmojiCategory.food,
    ),
    FunetEmojiModel(
      id: '56',
      name: 'Burger',
      glyph: '🍔',
      category: FunetEmojiCategory.food,
    ),
    // —— Travel / objects / symbols ——
    FunetEmojiModel(
      id: '57',
      name: 'Fusée',
      glyph: '🚀',
      category: FunetEmojiCategory.travel,
    ),
    FunetEmojiModel(
      id: '58',
      name: 'Avion',
      glyph: '✈️',
      category: FunetEmojiCategory.travel,
    ),
    FunetEmojiModel(
      id: '59',
      name: 'Musique',
      glyph: '🎵',
      category: FunetEmojiCategory.objects,
    ),
    FunetEmojiModel(
      id: '60',
      name: 'Caméra',
      glyph: '📷',
      category: FunetEmojiCategory.objects,
    ),
    FunetEmojiModel(
      id: '61',
      name: 'Mobile',
      glyph: '📱',
      category: FunetEmojiCategory.objects,
    ),
    FunetEmojiModel(
      id: '62',
      name: 'Check',
      glyph: '✅',
      category: FunetEmojiCategory.symbols,
    ),
    FunetEmojiModel(
      id: '63',
      name: '100',
      glyph: '💯',
      category: FunetEmojiCategory.symbols,
    ),
    FunetEmojiModel(
      id: '64',
      name: 'Boom',
      glyph: '💥',
      category: FunetEmojiCategory.symbols,
    ),
  ];

  static List<FunetEmojiModel> byCategory(FunetEmojiCategory category) =>
      all.where((e) => e.category == category).toList(growable: false);

  static FunetEmojiModel? byGlyph(String glyph) {
    for (final e in all) {
      if (e.glyph == glyph) return e;
    }
    return null;
  }

  static FunetEmojiModel? byId(String id) {
    for (final e in all) {
      if (e.id == id) return e;
    }
    return null;
  }
}
