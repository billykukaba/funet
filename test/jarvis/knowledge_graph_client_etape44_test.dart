import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';

void main() {
  group('Étape 44 — Knowledge graph client (FUNET host only)', () {
    test(
      'JarvisClient exposes knowledge-graph façade without local semantic brain',
      () {
        final client = JarvisClient();
        expect(client.knowledgeGraphStatus, isA<Function>());
        expect(client.knowledgeGraphQuery, isA<Function>());
        expect(client.knowledgeGraphContext, isA<Function>());
        expect(client.knowledgeGraphAssist, isA<Function>());
      },
    );
  });
}
