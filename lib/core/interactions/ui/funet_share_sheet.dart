import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:funet/core/data/interaction_mock_data.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';

void showFunetShareSheet(
  BuildContext context, {
  required FunetContentTarget target,
}) {
  showFunetSheet(
    context,
    child: _FunetShareSheet(target: target),
  );
}

class _FunetShareSheet extends StatelessWidget {
  const _FunetShareSheet({required this.target});

  final FunetContentTarget target;

  @override
  Widget build(BuildContext context) {
    final sharers = InteractionMockData.sharersFor(target.id);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FunetSheetHeader(
          title: 'Partager',
          subtitle: target.title,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _ShareChip(
                icon: FunetSymbols.link,
                label: 'Copier',
                onTap: () {
                  Clipboard.setData(
                    ClipboardData(text: 'https://funet.app/${target.id}'),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Lien copié'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
              const SizedBox(width: 10),
              const _ShareChip(icon: FunetSymbols.send, label: 'Message'),
              const SizedBox(width: 10),
              const _ShareChip(icon: FunetSymbols.fusion, label: 'Fusion'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Partagé par',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: FunetColorRoles.secondaryText,
              ),
            ),
          ),
        ),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            itemCount: sharers.length,
            itemBuilder: (_, i) {
              final user = sharers[i];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(user.avatarUrl),
                ),
                title: Text(user.username),
                onTap: () {
                  Navigator.pop(context);
                  ProfileNavigation.openUsername(context, user.username);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ShareChip extends StatelessWidget {
  const _ShareChip({
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                FunetIcon(icon, color: FunetColorRoles.neutralIcon),
                const SizedBox(height: 6),
                Text(label, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
