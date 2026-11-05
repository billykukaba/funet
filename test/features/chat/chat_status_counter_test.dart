import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/story/status_state_repository.dart';
import 'package:funet/omni/agents/chat/chat_status_counter.dart';

void main() {
  late StatusStateRepository repo;

  setUp(() {
    repo = StatusStateRepository.instance;
    repo.seedFromStrip();
  });

  test('CAS 1 — compteur 0 masqué quand tout lu', () {
    for (final id in List<String>.from(repo.unreadIds)) {
      repo.markViewed(id);
    }
    expect(ChatStatusCounter.statusCount, 0);
    expect(ChatStatusCounter.hidden, isTrue);
    expect(ChatStatusCounter.display, isEmpty);
  });

  test('CAS 2/3 — compteur reflète les non-lus', () {
    repo.seedFromStrip();
    final n = ChatStatusCounter.statusCount;
    expect(n, greaterThan(0));
    expect(ChatStatusCounter.display, isNotEmpty);
    expect(ChatStatusCounter.hidden, isFalse);
  });

  test('CAS 4 — consultation décrémente', () {
    repo.seedFromStrip();
    final before = ChatStatusCounter.statusCount;
    final id = repo.unreadIds.first;
    repo.markViewed(id);
    expect(ChatStatusCounter.statusCount, before - 1);
  });

  test('CAS 5 — tout consulté → 0', () {
    repo.seedFromStrip();
    for (final id in List<String>.from(repo.unreadIds)) {
      repo.markViewed(id);
    }
    expect(ChatStatusCounter.statusCount, 0);
  });

  test('CAS 6 — nouveau Statut augmente', () {
    repo.seedFromStrip();
    for (final id in List<String>.from(repo.unreadIds)) {
      repo.markViewed(id);
    }
    expect(ChatStatusCounter.statusCount, 0);
    repo.addIncoming(
      authorId: 'new1',
      authorName: 'Billy',
      avatarUrl: 'https://example.com/a.png',
    );
    expect(ChatStatusCounter.statusCount, 1);
  });

  test('CAS 7 — expiration diminue', () {
    repo.seedFromStrip();
    final before = ChatStatusCounter.statusCount;
    final id = repo.unreadIds.first;
    repo.markExpired(id);
    expect(ChatStatusCounter.statusCount, before - 1);
  });

  test('CAS 8 — refresh conserve viewed', () {
    repo.seedFromStrip();
    final id = repo.unreadIds.first;
    repo.markViewed(id);
    final afterView = ChatStatusCounter.statusCount;
    repo.refresh();
    expect(ChatStatusCounter.statusCount, afterView);
  });

  test('grands nombres — badge 9+', () {
    repo.seedFromStrip();
    for (final id in List<String>.from(repo.unreadIds)) {
      repo.markViewed(id);
    }
    for (var i = 0; i < 12; i++) {
      repo.addIncoming(
        authorId: 'x$i',
        authorName: 'User$i',
        avatarUrl: 'https://example.com/$i.png',
      );
    }
    expect(ChatStatusCounter.statusCount, greaterThan(9));
    expect(ChatStatusCounter.display, '9+');
  });
}
