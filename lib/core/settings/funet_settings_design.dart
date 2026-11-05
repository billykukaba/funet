import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';

/// ===============================================================
/// FUNET — SETTINGS DESIGN SYSTEM
/// ===============================================================
///
/// Système visuel officiel des paramètres FUNET.
///
/// Principes :
/// - groupes de paramètres ;
/// - icônes colorées ;
/// - titre + description ;
/// - séparateurs subtils ;
/// - chevron ;
/// - cartes arrondies ;
/// - hiérarchie Apple/Telegram-inspired ;
/// - identité visuelle FUNET.
///
/// IMPORTANT :
/// Ce fichier ne contient aucune logique métier.
/// Il contient uniquement les composants visuels.
///
/// Les actions sont injectées par callbacks.
/// ===============================================================

class FunetSettingsColors {
  FunetSettingsColors._();

  static const background = Color(0xFF050A10);
  /// Surface des cartes — contraste subtil vs fond page.
  static const surface = Color(0xFF121A24);
  static const surfaceSecondary = Color(0xFF151E27);

  static const title = Color(0xFFF4F8FC);
  static const subtitle = Color(0xFF8D9AA7);

  /// Contour de carte uniquement (jamais entre les lignes).
  static const divider = Color(0x1424AFFF);
  static const cardOutline = Color(0x1824AFFF);

  static const funetBlue = Color(0xFF19A9FF);

  static const account = Color(0xFF199CFF);
  static const appearance = Color(0xFF9A5CFF);
  static const privacy = Color(0xFF35C96F);
  static const notifications = Color(0xFFFF5267);
  static const messages = Color(0xFF21C8E8);
  static const storage = Color(0xFFFF9D32);
  static const devices = Color(0xFF22BFD0);
  /// Alias session (appareils / sessions actives).
  static const session = devices;
  static const fusion = Color(0xFF527DFF);
  static const omni = Color(0xFFB65CFF);
  static const accessibility = Color(0xFF687CFF);
  static const help = Color(0xFFFFA62B);
  static const about = Color(0xFF81909E);
  static const danger = Color(0xFFFF5267);

  /// Couleur sémantique stable d'une entrée de paramètres
  /// (même entrée → même couleur sur toutes les pages).
  static Color forSetting({
    required IconData icon,
    required String label,
  }) {
    final l = label.toLowerCase();
    bool has(List<String> keys) => keys.any(l.contains);

    if (has(['notif', 'alerte'])) {
      return notifications;
    }
    if (has(['fusion'])) return fusion;
    if (has(['omni', 'assistant', 'intelligence', ' ia']) ||
        icon == FunetSymbols.autoAwesome) {
      return omni;
    }
    if (has(['accessib'])) return accessibility;
    if (has([
      'confidential',
      'privé',
      'priv',
      'sécur',
      'secur',
      'bloq',
      'confiance',
      'qui peut',
      '2fa',
    ])) {
      return privacy;
    }
    if (has(['appareil', 'session', 'device', 'déconnect', 'deconnect'])) {
      return has(['déconnect', 'deconnect']) ? danger : session;
    }
    if (has([
      'stockage',
      'données',
      'cache',
      'télécharg',
      'telecharg',
      'sauvegard',
      'enregistr',
      'favori',
      'historique',
    ])) {
      return storage;
    }
    if (has(['message', 'messagerie', 'chat', 'appel', 'audio'])) {
      return messages;
    }
    if (has([
      'apparence',
      'thème',
      'theme',
      'fond',
      'langue',
      'police',
      'style',
      'personnalis',
    ])) {
      return appearance;
    }
    if (has(['aide', 'support', 'faq'])) return help;
    if (has(['propos', 'version'])) return about;
    if (has(['compte', 'profil', 'paramètres', 'abonn', 'moi'])) {
      return account;
    }
    if (icon == FunetSymbols.notifications) return notifications;
    if (icon == FunetSymbols.lock || icon == FunetSymbols.shield) {
      return privacy;
    }
    return funetBlue;
  }
}

/// ===============================================================
/// CATÉGORIE
/// ===============================================================

class FunetSettingsSection extends StatelessWidget {
  const FunetSettingsSection({
    super.key,
    required this.children,
    this.title,
    this.description,
    this.showDividers = true,
  });

  final String? title;
  final String? description;
  final List<Widget> children;

  /// Telegram-style dense card : sans filets entre les lignes.
  final bool showDividers;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 22,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                22,
                2,
                22,
                10,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  title!,
                  style: const TextStyle(
                    color: FunetSettingsColors.funetBlue,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.35,
                  ),
                ),
              ),
            ),
          ],
          if (description != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                22,
                0,
                22,
                10,
              ),
              child: Text(
                description!,
                style: const TextStyle(
                  color: FunetSettingsColors.subtitle,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ),
          ],
          // Une seule carte continue — jamais de filets entre les lignes
          // lorsque [showDividers] est false (page Paramètres principale).
          Container(
            margin: const EdgeInsets.symmetric(
              horizontal: 14,
            ),
            decoration: BoxDecoration(
              color: FunetSettingsColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: FunetSettingsColors.cardOutline,
                width: 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: showDividers ? _withDividers(children) : children,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _withDividers(
    List<Widget> items,
  ) {
    final result = <Widget>[];

    for (var i = 0; i < items.length; i++) {
      result.add(items[i]);

      if (i < items.length - 1) {
        result.add(
          const Divider(
            height: 1,
            thickness: 0.6,
            indent: 72,
            endIndent: 16,
            color: FunetSettingsColors.divider,
          ),
        );
      }
    }

    return result;
  }
}

/// ===============================================================
/// LIGNE PRINCIPALE
/// ===============================================================

class FunetSettingsTile extends StatelessWidget {
  const FunetSettingsTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.titleColor,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;

  final String title;
  final String? subtitle;
  final Color? titleColor;

  final Widget? trailing;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: 64,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    FunetSettingsIcon(
                      icon: icon,
                      color: iconColor,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: titleColor ?? FunetSettingsColors.title,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                              letterSpacing: -0.1,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 3),
                            Text(
                              subtitle!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: FunetSettingsColors.subtitle,
                                fontSize: 12.5,
                                height: 1.3,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    trailing ??
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: FunetSettingsColors.subtitle.withValues(
                            alpha: 0.72,
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ===============================================================
/// ICÔNE COLORÉE
/// ===============================================================

class FunetSettingsIcon extends StatelessWidget {
  const FunetSettingsIcon({
    super.key,
    required this.icon,
    required this.color,
    this.size = 40,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(
            size * 0.28,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.14),
              blurRadius: 8,
              spreadRadius: -2,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: size * 0.53,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// ===============================================================
/// SWITCH
/// ===============================================================

class FunetSettingsSwitch extends StatelessWidget {
  const FunetSettingsSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Switch.adaptive(
      value: value,
      onChanged: onChanged,
      activeTrackColor: FunetSettingsColors.funetBlue,
      activeThumbColor: Colors.white,
    );
  }
}

/// ===============================================================
/// VALEUR
/// ===============================================================

class FunetSettingsValue extends StatelessWidget {
  const FunetSettingsValue({
    super.key,
    required this.value,
    this.color,
  });

  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 140),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color ?? FunetSettingsColors.subtitle,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: FunetSettingsColors.subtitle,
          ),
        ],
      ),
    );
  }
}

/// ===============================================================
/// HEADER
/// ===============================================================

class FunetSettingsHeader extends StatelessWidget {
  const FunetSettingsHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.onSearch,
    this.onChannels,
    this.onMore,
  });

  final String title;
  final String? subtitle;

  final VoidCallback? onBack;
  final VoidCallback? onSearch;

  /// Accès liste Chaînes (Store) — à droite, après la recherche.
  final VoidCallback? onChannels;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          12,
          8,
          8,
          8,
        ),
        child: Row(
          children: [
            if (onBack != null)
              IconButton(
                onPressed: onBack,
                tooltip: 'Retour',
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                ),
                color: FunetSettingsColors.title,
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: FunetSettingsColors.title,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: FunetSettingsColors.subtitle,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            if (onSearch != null)
              IconButton(
                onPressed: onSearch,
                tooltip: 'Rechercher',
                icon: const Icon(
                  Icons.search_rounded,
                ),
                color: FunetSettingsColors.title,
              ),
            if (onChannels != null)
              Semantics(
                button: true,
                label: 'Mes Chaînes',
                child: IconButton(
                  onPressed: onChannels,
                  tooltip: 'Mes Chaînes',
                  icon: FunetIcon(
                    FunetSymbols.badge,
                    color: FunetSettingsColors.title,
                    semanticLabel: 'Mes Chaînes',
                  ),
                ),
              ),
            if (onMore != null)
              IconButton(
                onPressed: onMore,
                tooltip: 'Plus d’options',
                icon: const Icon(
                  Icons.more_vert_rounded,
                ),
                color: FunetSettingsColors.title,
              ),
          ],
        ),
      ),
    );
  }
}

/// ===============================================================
/// RECHERCHE
/// ===============================================================

class FunetSettingsSearchField extends StatelessWidget {
  const FunetSettingsSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hintText = 'Rechercher un paramètre',
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(
        color: FunetSettingsColors.divider,
        width: 0.8,
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
      child: TextField(
        controller: controller,
        autofocus: true,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        cursorColor: FunetSettingsColors.funetBlue,
        style: const TextStyle(
          color: FunetSettingsColors.title,
          fontSize: 15,
        ),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: FunetSettingsColors.surface,
          hintText: hintText,
          hintStyle: const TextStyle(
            color: FunetSettingsColors.subtitle,
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: FunetSettingsColors.subtitle,
            size: 20,
          ),
          enabledBorder: border,
          border: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(
              color: FunetSettingsColors.funetBlue,
              width: 1,
            ),
          ),
        ),
      ),
    );
  }
}

/// ===============================================================
/// APPARITION DISCRÈTE DES GROUPES
/// ===============================================================

class FunetSettingsAppear extends StatelessWidget {
  const FunetSettingsAppear({
    super.key,
    required this.child,
    this.index = 0,
  });

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return child;
    }
    final delay = index.clamp(0, 6) * 40;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 260 + delay),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 10),
          child: child,
        ),
      ),
    );
  }
}

/// ===============================================================
/// PROFIL HEADER — zone identité (haut de page Paramètres)
/// ===============================================================

/// [avatar] : avatar FUNET existant (ex. `FunetAvatar`), qui porte
/// déjà l'anneau de profil officiel — aucun anneau recréé ici.
///
/// Disposition centrée : photo → nom → @username → info courte.
class FunetSettingsProfileHeader extends StatelessWidget {
  const FunetSettingsProfileHeader({
    super.key,
    required this.avatar,
    required this.name,
    required this.username,
    this.subtitle,
    this.statusLabel,
    this.onTap,
    this.avatarSize = 108,
  });

  final Widget avatar;
  final String name;
  final String username;

  /// Bio courte, localisation, ou ligne d’identité.
  final String? subtitle;

  /// Pastille discrète (ex. « En ligne », « Premium »).
  final String? statusLabel;

  final VoidCallback? onTap;
  final double avatarSize;

  @override
  Widget build(BuildContext context) {
    final bio = subtitle?.trim();
    final status = statusLabel?.trim();

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 22),
      child: MergeSemantics(
        child: Semantics(
          button: onTap != null,
          label: '$name, $username. Voir mon profil',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Column(
              children: [
                SizedBox.square(
                  dimension: avatarSize,
                  child: ExcludeSemantics(child: avatar),
                ),
                const SizedBox(height: 16),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: FunetSettingsColors.title,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  username,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: FunetSettingsColors.funetBlue.withValues(alpha: 0.92),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.1,
                  ),
                ),
                if (bio != null && bio.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    bio,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: FunetSettingsColors.subtitle,
                      fontSize: 13,
                      height: 1.4,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
                if (status != null && status.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    status,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: FunetSettingsColors.funetBlue.withValues(
                        alpha: 0.85,
                      ),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Voir mon profil',
                      style: TextStyle(
                        color: FunetSettingsColors.subtitle.withValues(
                          alpha: 0.95,
                        ),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: FunetSettingsColors.subtitle.withValues(
                        alpha: 0.75,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ligne d’action sensible (déconnexion) — même anatomie, accent danger.
class FunetSettingsDangerTile extends StatelessWidget {
  const FunetSettingsDangerTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Identifiable sans agressivité : titre danger, chevron discret.
    return FunetSettingsTile(
      icon: icon,
      iconColor: FunetSettingsColors.danger,
      title: title,
      titleColor: FunetSettingsColors.danger,
      subtitle: subtitle,
      trailing: Icon(
        Icons.chevron_right_rounded,
        size: 20,
        color: FunetSettingsColors.danger.withValues(alpha: 0.55),
      ),
      onTap: onTap,
    );
  }
}

/// ===============================================================
/// PAGE COMPLETE
/// ===============================================================

class FunetSettingsScaffold extends StatelessWidget {
  const FunetSettingsScaffold({
    super.key,
    required this.body,
    this.header,
  });

  final Widget body;
  final Widget? header;

  static const double _maxContentWidth = 720;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final content = CustomScrollView(
      slivers: [
        if (header != null)
          SliverToBoxAdapter(
            child: _centered(header!),
          ),
        SliverToBoxAdapter(
          child: _centered(body),
        ),
        SliverToBoxAdapter(
          child: SizedBox(height: 24 + bottomInset),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: FunetSettingsColors.background,
      // Fond « Réglages » personnalisé par l'utilisateur, s'il existe.
      body: ListenableBuilder(
        listenable: FunetBackgroundStore.instance,
        child: content,
        builder: (context, child) {
          final custom = FunetBackgroundStore.instance
              .resolved(FunetBackgroundScope.settings)
              .hasVisual;
          if (!custom) return child!;
          return FunetBackgroundLayer(
            scope: FunetBackgroundScope.settings,
            child: child!,
          );
        },
      ),
    );
  }

  Widget _centered(Widget child) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: child,
      ),
    );
  }
}
