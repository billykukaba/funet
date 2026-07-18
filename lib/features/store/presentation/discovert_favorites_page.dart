import 'package:flutter/material.dart';
import 'package:funet/core/interactions/discovert_favorites_store.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/core/theme/funet_icons.dart';

class DiscovertFavoritesPage extends StatelessWidget {
  const DiscovertFavoritesPage({super.key});

  static void open(BuildContext context) {
    openFunetFullscreen(context, const DiscovertFavoritesPage());
  }

  @override
  Widget build(BuildContext context) {
    final items = DiscovertFavoritesStore.items;

    return FunetFullscreenScaffold(
      title: 'Discovert favoris',
      subtitle: '${items.length} événement${items.length == 1 ? '' : 's'} sauvegardé${items.length == 1 ? '' : 's'}',
      body: items.isEmpty
          ? Center(
              child: Text(
                'Aucun Discovert favori.\nFavorisez un Discovert depuis le fil.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withOpacity(0.5)),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final item = items[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        item.mediaUrl,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${item.authorName} · ${item.caption}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const FunetIcon(
                      FunetSymbols.star,
                      filled: true,
                      color: Color(0xFFFFD54F),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
