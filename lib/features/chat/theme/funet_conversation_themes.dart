import 'package:flutter/material.dart';
import 'package:funet/features/chat/theme/funet_conversation_pattern_engine.dart';

/// ===============================================================
/// FUNET â€” CONVERSATION THEMES
/// ===============================================================
///
/// SystÃ¨me officiel des thÃ¨mes de conversation FUNET.
///
/// THÃˆMES DISPONIBLES :
///
/// 1. GRIS      â†’ thÃ¨me par dÃ©faut
/// 2. FUNET BLUE
/// 3. ROSE
/// 4. NOIR
/// 5. BLANC
///
/// IMPORTANT :
///
/// Le thÃ¨me modifie uniquement l'apparence visuelle de la
/// conversation.
///
/// Il NE modifie PAS :
/// - les messages ;
/// - leur contenu ;
/// - leur structure ;
/// - leur modÃ¨le ;
/// - leur ordre ;
/// - leur logique ;
/// - leur taille ;
/// - leur comportement.
///
/// Les bulles existantes doivent rester les mÃªmes widgets.
/// Seules leurs couleurs/thÃ¨mes peuvent recevoir les tokens
/// du thÃ¨me.
/// ===============================================================

enum FunetConversationThemeId {
  gray,
  funetBlue,
  rose,
  black,
  white,
}

/// ===============================================================
/// THEME DATA
/// ===============================================================

class FunetConversationTheme {
  const FunetConversationTheme({
    required this.id,
    required this.name,
    required this.description,
    required this.background,
    required this.backgroundSecondary,
    required this.primaryColor,
    required this.secondaryColor,
    required this.incomingBubbleColor,
    required this.outgoingBubbleColor,
    required this.inputBackground,
    required this.inputBorder,
    required this.iconColor,
    required this.secondaryIconColor,
    required this.textColor,
    required this.secondaryTextColor,
    required this.patternColor,
    required this.patternOpacity,
    required this.isLight,
  });

  final FunetConversationThemeId id;

  final String name;
  final String description;

  final Color background;
  final Color backgroundSecondary;

  final Color primaryColor;
  final Color secondaryColor;

  final Color incomingBubbleColor;
  final Color outgoingBubbleColor;

  final Color inputBackground;
  final Color inputBorder;

  final Color iconColor;
  final Color secondaryIconColor;

  final Color textColor;
  final Color secondaryTextColor;

  final Color patternColor;
  final double patternOpacity;

  final bool isLight;
}

/// ===============================================================
/// OFFICIAL THEMES
/// ===============================================================

class FunetConversationThemes {
  FunetConversationThemes._();

  // =============================================================
  // 1. GRIS â€” DEFAULT FUNET
  // =============================================================

  static const FunetConversationTheme gray =
      FunetConversationTheme(
    id: FunetConversationThemeId.gray,
    name: 'Gris',
    description: 'Sombre â€¢ Moderne â€¢ Polyvalent',

    background: Color(0xFF30343A),
    backgroundSecondary: Color(0xFF25292E),

    primaryColor: Color(0xFF19A9FF),
    secondaryColor: Color(0xFF8C96A0),

    incomingBubbleColor: Color(0xFF252B31),
    outgoingBubbleColor: Color(0xFF168DFF),

    inputBackground: Color(0xFF252A30),
    inputBorder: Color(0x667A838C),

    iconColor: Color(0xFFF4F7FA),
    secondaryIconColor: Color(0xFFB9C2CA),

    textColor: Color(0xFFF5F7F9),
    secondaryTextColor: Color(0xFFB8C0C8),

    patternColor: Color(0xFFDCE3EA),
    patternOpacity: 0.075,

    isLight: false,
  );

  // =============================================================
  // 2. FUNET BLUE
  // =============================================================

  static const FunetConversationTheme funetBlue =
      FunetConversationTheme(
    id: FunetConversationThemeId.funetBlue,
    name: 'FUNET Bleu',
    description: 'Moderne â€¢ Ã‰lÃ©gant â€¢ Signature FUNET',

    background: Color(0xFF031426),
    backgroundSecondary: Color(0xFF061C32),

    primaryColor: Color(0xFF19A9FF),
    secondaryColor: Color(0xFF5BD7FF),

    incomingBubbleColor: Color(0xFF142231),
    outgoingBubbleColor: Color(0xFF168DFF),

    inputBackground: Color(0xFF101D2A),
    inputBorder: Color(0x6619A9FF),

    iconColor: Color(0xFFEAF8FF),
    secondaryIconColor: Color(0xFF9ACCE8),

    textColor: Color(0xFFF3FAFF),
    secondaryTextColor: Color(0xFFA9C9DC),

    patternColor: Color(0xFF159EFF),
    patternOpacity: 0.12,

    isLight: false,
  );

  // =============================================================
  // 3. ROSE
  // =============================================================

  static const FunetConversationTheme rose =
      FunetConversationTheme(
    id: FunetConversationThemeId.rose,
    name: 'Rose',
    description: 'Doux â€¢ Romantique â€¢ Ã‰lÃ©gant',

    background: Color(0xFF210713),
    backgroundSecondary: Color(0xFF350A1E),

    primaryColor: Color(0xFFFF78B6),
    secondaryColor: Color(0xFFFFB4D5),

    incomingBubbleColor: Color(0xFF29212A),
    outgoingBubbleColor: Color(0xFFFF72AD),

    inputBackground: Color(0xFF211923),
    inputBorder: Color(0x66FF78B6),

    iconColor: Color(0xFFFFF3F8),
    secondaryIconColor: Color(0xFFE7A8C6),

    textColor: Color(0xFFFFF5F9),
    secondaryTextColor: Color(0xFFE6B6CA),

    patternColor: Color(0xFFFF4C9B),
    patternOpacity: 0.16,

    isLight: false,
  );

  // =============================================================
  // 4. NOIR
  // =============================================================

  static const FunetConversationTheme black =
      FunetConversationTheme(
    id: FunetConversationThemeId.black,
    name: 'Noir',
    description: 'Profond â€¢ Minimaliste â€¢ Premium',

    background: Color(0xFF050607),
    backgroundSecondary: Color(0xFF0B0D0F),

    primaryColor: Color(0xFF19A9FF),
    secondaryColor: Color(0xFF9BA5AD),

    incomingBubbleColor: Color(0xFF15191D),
    outgoingBubbleColor: Color(0xFF168DFF),

    inputBackground: Color(0xFF0D1013),
    inputBorder: Color(0x665F6870),

    iconColor: Color(0xFFF5F7F8),
    secondaryIconColor: Color(0xFFAAB2B8),

    textColor: Color(0xFFF5F6F7),
    secondaryTextColor: Color(0xFFAAB1B8),

    patternColor: Color(0xFFBFC7CE),
    patternOpacity: 0.065,

    isLight: false,
  );

  // =============================================================
  // 5. BLANC
  // =============================================================

  static const FunetConversationTheme white =
      FunetConversationTheme(
    id: FunetConversationThemeId.white,
    name: 'Blanc',
    description: 'Lumineux â€¢ Ã‰purÃ© â€¢ Moderne',

    background: Color(0xFFF4F7FA),
    backgroundSecondary: Color(0xFFE9EEF3),

    primaryColor: Color(0xFF168DFF),
    secondaryColor: Color(0xFF4B6C87),

    incomingBubbleColor: Color(0xFFE0E7EE),
    outgoingBubbleColor: Color(0xFF168DFF),

    inputBackground: Color(0xFFFFFFFF),
    inputBorder: Color(0x558A9AA8),

    iconColor: Color(0xFF173047),
    secondaryIconColor: Color(0xFF52697D),

    textColor: Color(0xFF152333),
    secondaryTextColor: Color(0xFF526679),

    patternColor: Color(0xFF168DFF),
    patternOpacity: 0.075,

    isLight: true,
  );

  // =============================================================
  // DEFAULT
  // =============================================================

  static const FunetConversationTheme defaultTheme = funetBlue;

  // =============================================================
  // GETTER
  // =============================================================

  static FunetConversationTheme fromId(
    FunetConversationThemeId id,
  ) {
    switch (id) {
      case FunetConversationThemeId.gray:
        return gray;

      case FunetConversationThemeId.funetBlue:
        return funetBlue;

      case FunetConversationThemeId.rose:
        return rose;

      case FunetConversationThemeId.black:
        return black;

      case FunetConversationThemeId.white:
        return white;
    }
  }

  static const List<FunetConversationTheme> all = [
    gray,
    funetBlue,
    rose,
    black,
    white,
  ];
}

/// ===============================================================
/// CONVERSATION BACKGROUND
/// ===============================================================
///
/// Fond avec motif dÃ©coratif subtil.
///
/// Les messages restent au-dessus.
/// Le motif ne doit jamais modifier leur gÃ©omÃ©trie.
/// ===============================================================

class FunetConversationBackground
    extends StatelessWidget {
  const FunetConversationBackground({
    super.key,
    required this.theme,
    required this.child,
  });

  final FunetConversationTheme theme;

  final Widget child;

  static FunetConversationPatternConfig patternConfigFor(
    FunetConversationTheme theme,
  ) {
    switch (theme.id) {
      case FunetConversationThemeId.funetBlue:
        return FunetConversationPatternThemes.funetBlue;
      case FunetConversationThemeId.rose:
        return FunetConversationPatternThemes.rose;
      case FunetConversationThemeId.black:
        return FunetConversationPatternThemes.black;
      case FunetConversationThemeId.gray:
        return FunetConversationPatternThemes.gray;
      case FunetConversationThemeId.white:
        return FunetConversationPatternThemes.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.background,
            theme.backgroundSecondary,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                key: const ValueKey('funet-conversation-pattern'),
                child: FunetConversationPatternBackground(
                  config: patternConfigFor(theme),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// ===============================================================
/// THEME SELECTOR
/// ===============================================================
///
/// Petit sÃ©lecteur rÃ©utilisable pour le menu
/// "Modifier le thÃ¨me".
/// ===============================================================

class FunetConversationThemeSelector
    extends StatelessWidget {
  const FunetConversationThemeSelector({
    super.key,
    required this.selectedTheme,
    required this.onThemeSelected,
  });

  final FunetConversationThemeId selectedTheme;

  final ValueChanged<FunetConversationThemeId>
      onThemeSelected;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: FunetConversationThemes.all.length,
      separatorBuilder: (_, __) => const SizedBox(
        height: 12,
      ),
      itemBuilder: (context, index) {
        final theme =
            FunetConversationThemes.all[index];

        final selected =
            theme.id == selectedTheme;

        return GestureDetector(
          onTap: () => onThemeSelected(theme.id),
          child: AnimatedContainer(
            duration: const Duration(
              milliseconds: 180,
            ),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.background,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected
                    ? theme.primaryColor
                    : theme.inputBorder,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        theme.primaryColor,
                        theme.secondaryColor,
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        theme.name,
                        style: TextStyle(
                          color: theme.textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        theme.description,
                        style: TextStyle(
                          color:
                              theme.secondaryTextColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  Icon(
                    Icons.check_circle_rounded,
                    color: theme.primaryColor,
                    size: 24,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// ===============================================================
/// SCOPE — injection des tokens dans la conversation
/// ===============================================================
///
/// Permet à [FunetFlowBubble] / header / saisie de lire le thème
/// actif SANS recréer les widgets de messages.
class FunetActiveConversationTheme extends InheritedWidget {
  const FunetActiveConversationTheme({
    super.key,
    required this.theme,
    required super.child,
  });

  final FunetConversationTheme theme;

  static FunetConversationTheme? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<FunetActiveConversationTheme>()
        ?.theme;
  }

  static FunetConversationTheme of(BuildContext context) {
    return maybeOf(context) ?? FunetConversationThemes.defaultTheme;
  }

  @override
  bool updateShouldNotify(covariant FunetActiveConversationTheme oldWidget) {
    return oldWidget.theme.id != theme.id;
  }
}
