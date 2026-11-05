/// Type affiché en badge discret en haut à gauche d’une publication Home.
enum PublicationBadgeKind {
  video,
  photo,
  futext,
  discovert,
  flow,
  livePast,
  shortLive,
  announcement,
}

extension PublicationBadgeKindLabel on PublicationBadgeKind {
  String get label => switch (this) {
        PublicationBadgeKind.video => 'VIDEO',
        PublicationBadgeKind.photo => 'PHOTO',
        PublicationBadgeKind.futext => 'FUTEXT',
        PublicationBadgeKind.discovert => 'DISCOVERT',
        PublicationBadgeKind.flow => 'FLOW',
        PublicationBadgeKind.livePast => 'LIVE PASSÉ',
        PublicationBadgeKind.shortLive => 'SHORT LIVE',
        PublicationBadgeKind.announcement => 'ANNONCE',
      };
}
