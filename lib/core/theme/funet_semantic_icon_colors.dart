/// Couleurs sémantiques d’icônes — élégantes, pas un arc-en-ciel.
library;

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';

abstract final class FunetSemanticIconColors {
  static const Color like = FunetColors.likeRed;
  static const Color favorite = FunetColors.favoriteGold;
  /// Commentaire : neutre, pas bleu omniprésent.
  static const Color comment = Color(0xFFB0BEC5);
  static const Color share = Color(0xFF66BB6A);
  static const Color delete = FunetColorRoles.destructiveAction;
  static const Color success = FunetColorRoles.successState;
  static const Color warning = FunetColorRoles.warningState;
  static const Color error = FunetColorRoles.destructiveAction;
  static const Color micActive = Color(0xFF121212);
  static const Color micOnWhite = Color(0xFF121212);
  static const Color recording = FunetColorRoles.liveState;
  static const Color callAudio = FunetColorRoles.successState;
  static const Color callVideo = Color(0xFF42A5F5);
  static const Color notification = FunetColorRoles.warningState;
  static const Color premium = FunetColorRoles.premiumState;
  static const Color gallery = Color(0xFF81C784);
  /// Caméra / envoi médias — cyan premium, lisible sur fond sombre.
  static const Color camera = Color(0xFF4DD0E1);
  static const Color emoji = Color(0xFFFFD54F);
  static const Color security = Color(0xFF1565C0);
  static const Color download = Color(0xFF64B5F6);
  static const Color online = FunetColorRoles.onlineState;
  static const Color send = FunetColorRoles.activeIndicator;
  static const Color settings = Color(0xFF9E9E9E);
  static const Color privacy = Color(0xFF78909C);
  static const Color storage = Color(0xFF90A4AE);
  static const Color profile = Color(0xFFB0BEC5);
  static const Color inactive = FunetColorRoles.neutralIcon;
  static const Color explore = Color(0xFF80CBC4);
  static const Color ranking = Color(0xFFFFB74D);
  static const Color fusion = Color(0xFF4FC3F7);

  /// Couleur d’icône pour une entrée de paramètres / menu.
  static Color forSetting({
    required IconData icon,
    required String label,
  }) {
    final l = label.toLowerCase();
    if (l.contains('notif') ||
        l.contains('alerte') ||
        icon == FunetSymbols.notifications ||
        icon == FunetSymbols.notificationsActive) {
      return notification;
    }
    if (l.contains('sécur') ||
        l.contains('secur') ||
        l.contains('confiance') ||
        l.contains('blocage') ||
        l.contains('signal') ||
        icon == FunetSymbols.shield) {
      return security;
    }
    if (l.contains('priv') ||
        l.contains('confidential') ||
        icon == FunetSymbols.lock) {
      return privacy;
    }
    if (l.contains('télécharg') ||
        l.contains('telecharg') ||
        l.contains('download') ||
        icon == FunetSymbols.download) {
      return download;
    }
    if (l.contains('stock') ||
        l.contains('données') ||
        l.contains('donnees') ||
        icon == FunetSymbols.storage) {
      return storage;
    }
    if (l.contains('premium') ||
        l.contains('paiement') ||
        l.contains('monét') ||
        l.contains('monet') ||
        icon == FunetSymbols.workspacePremium ||
        icon == FunetSymbols.monetization) {
      return premium;
    }
    if (l.contains('appel') ||
        l.contains('call') ||
        icon == FunetSymbols.call) {
      return callAudio;
    }
    if (l.contains('vidéo') ||
        l.contains('video') ||
        icon == FunetSymbols.videocam) {
      return callVideo;
    }
    if (l.contains('fusion') || icon == FunetSymbols.fusion) {
      return fusion;
    }
    if (l.contains('profil') ||
        l.contains('compte') ||
        icon == FunetSymbols.person ||
        icon == FunetSymbols.accountCircle) {
      return profile;
    }
    if (l.contains('favori') ||
        l.contains('étoile') ||
        icon == FunetSymbols.star ||
        icon == FunetSymbols.bookmark) {
      return favorite;
    }
    if (l.contains('supprim') ||
        l.contains('corbeille') ||
        icon == FunetSymbols.delete) {
      return delete;
    }
    if (l.contains('param') ||
        l.contains('régl') ||
        l.contains('regl') ||
        icon == FunetSymbols.settings) {
      return settings;
    }
    if (l.contains('galerie') ||
        l.contains('photo') ||
        icon == FunetSymbols.image ||
        icon == FunetSymbols.photo) {
      return gallery;
    }
    if (l.contains('classement') || icon == FunetSymbols.leaderboard) {
      return ranking;
    }
    if (l.contains('explor') || icon == FunetSymbols.explore) {
      return explore;
    }
    return inactive;
  }
}
