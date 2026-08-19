/// Publications « À venir » — bandes-annonces / teasers pour Home.
class UpcomingTeaser {
  const UpcomingTeaser({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.mediaUrl,
    required this.author,
    required this.whenLabel,
  });

  final String id;
  final String title;
  final String subtitle;
  final String mediaUrl;
  final String author;
  final String whenLabel;
}

abstract final class UpcomingMockData {
  static const teasers = <UpcomingTeaser>[
    UpcomingTeaser(
      id: 'upcoming-1',
      title: 'Drop créateurs · Nuit FUNET',
      subtitle: 'Première mondiale · salle virtuelle',
      mediaUrl: 'https://picsum.photos/seed/upcoming-1/900/1200',
      author: '@AikoVibe',
      whenLabel: 'Demain 21:00',
    ),
    UpcomingTeaser(
      id: 'upcoming-2',
      title: 'Bande-annonce · Flow Sessions',
      subtitle: 'Exclusivité membres',
      mediaUrl: 'https://picsum.photos/seed/upcoming-2/900/1200',
      author: '@LucaMotion',
      whenLabel: 'Vendredi',
    ),
    UpcomingTeaser(
      id: 'upcoming-3',
      title: 'Teaser · Fusion Live Arena',
      subtitle: 'Invités surprise',
      mediaUrl: 'https://picsum.photos/seed/upcoming-3/900/1200',
      author: '@NovaPulse',
      whenLabel: 'Ce week-end',
    ),
    UpcomingTeaser(
      id: 'upcoming-4',
      title: 'Avant-première · Neon Stories',
      subtitle: 'Série courte FUNET',
      mediaUrl: 'https://picsum.photos/seed/upcoming-4/900/1200',
      author: '@MilaCraft',
      whenLabel: 'Lundi',
    ),
  ];
}
