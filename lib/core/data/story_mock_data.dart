class StoryItem {
  const StoryItem({
    required this.id,
    required this.author,
    required this.avatarUrl,
    required this.imageUrl,
    required this.caption,
  });

  final String id;
  final String author;
  final String avatarUrl;
  final String imageUrl;
  final String caption;
}

abstract final class StoryMockData {
  static final stories = List.generate(4, (i) {
    return StoryItem(
      id: 'story-$i',
      author: ['Mila Craft', 'Aiko Vibe', 'Luca Motion', 'NovaPulse'][i],
      avatarUrl: 'https://picsum.photos/seed/story-avatar-$i/200',
      imageUrl: MockDataStories.images[i],
      caption: 'Status FUNET · moment ${i + 1}',
    );
  });
}

abstract final class MockDataStories {
  static const images = [
    'https://picsum.photos/seed/story-1/540/900',
    'https://picsum.photos/seed/story-2/540/900',
    'https://picsum.photos/seed/story-3/540/900',
    'https://picsum.photos/seed/story-4/540/900',
  ];
}
