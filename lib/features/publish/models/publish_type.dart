import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_icons.dart';

enum PublishType {
  photo,
  video,
  videoFromPhotos,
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
      case PublishType.videoFromPhotos:
        return 'Vidéo depuis photos';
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
        return FunetSymbols.photo;
      case PublishType.video:
        return FunetSymbols.videocam;
      case PublishType.videoFromPhotos:
        return FunetSymbols.autoAwesome;
      case PublishType.fuText:
        return FunetSymbols.textFields;
      case PublishType.discovert:
        return FunetSymbols.event;
      case PublishType.story:
        return FunetSymbols.autoStories;
      case PublishType.shortVideo:
        return FunetSymbols.playCircle;
      case PublishType.liveAnnouncement:
        return FunetSymbols.sensors;
      case PublishType.eventAnnouncement:
        return FunetSymbols.celebration;
    }
  }

  String get description {
    switch (this) {
      case PublishType.photo:
        return 'Publier une image sur le fil';
      case PublishType.video:
        return 'Vidéo longue ou publication vidéo';
      case PublishType.videoFromPhotos:
        return 'Transformer une ou plusieurs photos en vidéo';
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
