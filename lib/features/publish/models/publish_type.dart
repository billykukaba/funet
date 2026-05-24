import 'package:flutter/material.dart';

enum PublishType {
  photo,
  video,
  fuText,
  discovert,
  story,
  shortVideo,
  liveAnnouncement,
  eventAnnouncement,
}

extension PublishTypeX on PublishType {
  String get label {
    switch (this) {
      case PublishType.photo:
        return 'Photo';
      case PublishType.video:
        return 'Vidéo';
      case PublishType.fuText:
        return 'FuText';
      case PublishType.discovert:
        return 'Discovert';
      case PublishType.story:
        return 'Story / Status';
      case PublishType.shortVideo:
        return 'Short video (Flow)';
      case PublishType.liveAnnouncement:
        return 'Annonce Live';
      case PublishType.eventAnnouncement:
        return 'Annonce événement';
    }
  }

  IconData get icon {
    switch (this) {
      case PublishType.photo:
        return Icons.photo_outlined;
      case PublishType.video:
        return Icons.videocam_outlined;
      case PublishType.fuText:
        return Icons.text_fields_rounded;
      case PublishType.discovert:
        return Icons.event_outlined;
      case PublishType.story:
        return Icons.auto_stories_outlined;
      case PublishType.shortVideo:
        return Icons.play_circle_outline;
      case PublishType.liveAnnouncement:
        return Icons.sensors;
      case PublishType.eventAnnouncement:
        return Icons.celebration_outlined;
    }
  }

  String get description {
    switch (this) {
      case PublishType.photo:
        return 'Publier une image sur le fil';
      case PublishType.video:
        return 'Vidéo longue ou publication vidéo';
      case PublishType.fuText:
        return 'Texte stylisé FuText';
      case PublishType.discovert:
        return 'Événement Discovert';
      case PublishType.story:
        return 'Status 24h immersif';
      case PublishType.shortVideo:
        return 'Clip vertical pour Flow';
      case PublishType.liveAnnouncement:
        return 'Prévenir vos abonnés d\'un live';
      case PublishType.eventAnnouncement:
        return 'Annoncer un événement FUNET';
    }
  }
}
