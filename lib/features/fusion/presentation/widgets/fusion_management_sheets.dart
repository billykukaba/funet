import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/features/fusion/domain/fusion_role.dart';
import 'package:funet/features/fusion/domain/fusion_room.dart';
import 'package:funet/features/fusion/domain/fusion_session_controller.dart';
import 'package:funet/features/fusion/domain/fusion_session_participant.dart';

/// Panneau Participants + Stage + Rooms (Host / Co-host / Participant).
Future<void> showFusionParticipantManagement({
  required BuildContext context,
  required FusionSessionController session,
  required VoidCallback onChanged,
  VoidCallback? onAddPerson,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: FunetColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        builder: (context, scrollController) {
          return AnimatedBuilder(
            animation: session,
            builder: (context, _) {
              return _ParticipantManagementBody(
                session: session,
                scrollController: scrollController,
                onChanged: onChanged,
                onAddPerson: onAddPerson,
              );
            },
          );
        },
      );
    },
  );
}

Future<void> showFusionBreakoutRooms({
  required BuildContext context,
  required FusionSessionController session,
  required VoidCallback onChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: FunetColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        builder: (context, scrollController) {
          return AnimatedBuilder(
            animation: session,
            builder: (context, _) {
              return _BreakoutRoomsBody(
                session: session,
                scrollController: scrollController,
                onChanged: onChanged,
              );
            },
          );
        },
      );
    },
  );
}

class _ParticipantManagementBody extends StatelessWidget {
  const _ParticipantManagementBody({
    required this.session,
    required this.scrollController,
    required this.onChanged,
    this.onAddPerson,
  });

  final FusionSessionController session;
  final ScrollController scrollController;
  final VoidCallback onChanged;
  final VoidCallback? onAddPerson;

  @override
  Widget build(BuildContext context) {
    final people = session.allParticipants;
    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: FunetColorRoles.neutralBorderSubtle,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Participants (${people.length})',
                    style: FunetTypography.titleMedium(),
                  ),
                ),
                if (session.canManageRooms)
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      showFusionBreakoutRooms(
                        context: context,
                        session: session,
                        onChanged: onChanged,
                      );
                    },
                    icon: const FunetIcon(FunetSymbols.hub, size: 18),
                    label: const Text('Rooms'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
              itemCount: people.length + (onAddPerson != null ? 1 : 0),
              itemBuilder: (context, i) {
                if (onAddPerson != null && i == people.length) {
                  return ListTile(
                    leading: const FunetIcon(FunetSymbols.personAdd),
                    title: const Text('Ajouter une personne'),
                    onTap: () {
                      Navigator.pop(context);
                      onAddPerson!();
                    },
                  );
                }
                final p = people[i];
                return _ParticipantTile(
                  participant: p,
                  session: session,
                  onChanged: onChanged,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticipantTile extends StatelessWidget {
  const _ParticipantTile({
    required this.participant,
    required this.session,
    required this.onChanged,
  });

  final FusionSessionParticipant participant;
  final FusionSessionController session;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final onStage = session.isOnStage(
      participant.displayName,
      roomId: participant.roomId,
    );
    final roomLabel = session.roomNameFor(participant.displayName);

    return ListTile(
      leading: FunetAvatar(
        imageUrl:
            'https://picsum.photos/seed/fusion-avatar-${participant.displayName}/200',
        size: FunetAvatarSizes.s,
      ),
      title: Text(
        participant.isLocal
            ? '${participant.displayName} · Vous'
            : participant.displayName,
      ),
      subtitle: Text(
        '${participant.role.labelFr} · $roomLabel'
        '${onStage ? ' · Stage' : ''}',
        style: FunetTypography.labelSmall(),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FunetIcon(
            participant.micMuted ? FunetSymbols.micOff : FunetSymbols.mic,
            size: 16,
            color: participant.micMuted
                ? FunetColorRoles.destructiveAction
                : FunetColorRoles.secondaryText,
          ),
          const SizedBox(width: 6),
          FunetIcon(
            participant.camOff ? FunetSymbols.videocamOff : FunetSymbols.videocam,
            size: 16,
            color: FunetColorRoles.secondaryText,
          ),
          IconButton(
            tooltip: 'Actions',
            icon: const FunetIcon(FunetSymbols.moreVert, size: 18),
            onPressed: () => _openActions(context),
          ),
        ],
      ),
      onTap: () {
        if (participant.roomId == session.viewingRoomId) {
          session.focusOnStage(participant.displayName);
          onChanged();
          Navigator.pop(context);
        }
      },
    );
  }

  Future<void> _openActions(BuildContext context) async {
    final p = participant;
    final canStage = session.canManageStage &&
        p.roomId == session.viewingRoomId;
    final onStage = session.isOnStage(p.displayName, roomId: p.roomId);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: FunetColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(p.displayName, style: FunetTypography.titleSmall()),
                subtitle: Text(p.role.labelFr),
              ),
              if (canStage)
                ListTile(
                  leading: const FunetIcon(FunetSymbols.recordVoiceOver),
                  title: Text(onStage ? 'Retirer du Stage' : 'Mettre sur le Stage'),
                  onTap: () {
                    if (onStage) {
                      session.removeFromStage(p.displayName);
                    } else {
                      session.addToStage(p.displayName);
                    }
                    onChanged();
                    Navigator.pop(ctx);
                  },
                ),
              if (canStage)
                ListTile(
                  leading: const FunetIcon(FunetSymbols.star),
                  title: const Text('Participant principal (Stage)'),
                  onTap: () {
                    session.setPrimaryStage(p.displayName);
                    onChanged();
                    Navigator.pop(ctx);
                  },
                ),
              if (session.canMuteOthers && !p.isLocal)
                ListTile(
                  leading: FunetIcon(
                    p.micMuted ? FunetSymbols.mic : FunetSymbols.micOff,
                  ),
                  title: Text(p.micMuted ? 'Réactiver le micro' : 'Couper le micro'),
                  onTap: () {
                    session.setMicMuted(p.displayName, !p.micMuted);
                    onChanged();
                    Navigator.pop(ctx);
                  },
                ),
              if (session.canManageRooms)
                ListTile(
                  leading: const FunetIcon(FunetSymbols.hub),
                  title: const Text('Déplacer vers une room'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await _pickRoom(context);
                  },
                ),
              if (session.canRemoveFromFusion && !p.isLocal)
                ListTile(
                  leading: const FunetIcon(
                    FunetSymbols.delete,
                    color: FunetColorRoles.destructiveAction,
                  ),
                  title: const Text(
                    'Retirer de la Fusion',
                    style: TextStyle(color: FunetColorRoles.destructiveAction),
                  ),
                  onTap: () {
                    session.removeFromFusion(p.displayName);
                    onChanged();
                    Navigator.pop(ctx);
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickRoom(BuildContext context) async {
    final rooms = session.openRooms;
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: FunetColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Choisir une room', style: FunetTypography.titleSmall()),
              ),
              for (final r in rooms)
                ListTile(
                  title: Text(r.name),
                  subtitle: Text(
                    '${session.countInRoom(r.id)} participant'
                    '${session.countInRoom(r.id) > 1 ? 's' : ''}'
                    '${r.capacity != null ? ' / ${r.capacity}' : ''}',
                  ),
                  onTap: () => Navigator.pop(ctx, r.id),
                ),
            ],
          ),
        );
      },
    );
    if (chosen == null) return;
    session.moveParticipant(participant.displayName, chosen);
    onChanged();
  }
}

class _BreakoutRoomsBody extends StatelessWidget {
  const _BreakoutRoomsBody({
    required this.session,
    required this.scrollController,
    required this.onChanged,
  });

  final FusionSessionController session;
  final ScrollController scrollController;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final rooms = session.breakoutRooms;
    final inBreakout = session.viewingRoomId != FusionRoom.mainId;

    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: FunetColorRoles.neutralBorderSubtle,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Breakout Rooms',
                    style: FunetTypography.titleMedium(),
                  ),
                ),
                if (inBreakout)
                  TextButton(
                    onPressed: () {
                      session.leaveBreakoutToMain();
                      onChanged();
                      Navigator.pop(context);
                    },
                    child: const Text('Main Room'),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Fusion · ${session.viewingRoom.name}',
                style: FunetTypography.labelSmall(),
              ),
            ),
          ),
          if (session.canManageRooms)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _createRoom(context),
                      icon: const FunetIcon(FunetSymbols.add, size: 18),
                      label: const Text('Créer'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: rooms.isEmpty
                          ? null
                          : () {
                              session.autoAssignToBreakouts();
                              onChanged();
                            },
                      child: const Text('Répartir'),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: rooms.isEmpty
                ? Center(
                    child: Text(
                      'Aucune Breakout Room',
                      style: FunetTypography.bodyMedium(),
                    ),
                  )
                : ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
                    itemCount: rooms.length,
                    itemBuilder: (context, i) {
                      final r = rooms[i];
                      final count = session.countInRoom(r.id);
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        color: FunetColors.surface,
                        child: ListTile(
                          title: Text(r.name),
                          subtitle: Text(
                            '$count participant${count > 1 ? 's' : ''}'
                            '${r.capacity != null ? ' · max ${r.capacity}' : ''}',
                          ),
                          trailing: Wrap(
                            spacing: 4,
                            children: [
                              TextButton(
                                onPressed: () {
                                  session.joinRoom(r.id);
                                  onChanged();
                                  Navigator.pop(context);
                                },
                                child: const Text('Rejoindre'),
                              ),
                              if (session.canManageRooms)
                                IconButton(
                                  tooltip: 'Fermer la room',
                                  icon: const FunetIcon(FunetSymbols.close, size: 18),
                                  onPressed: () {
                                    session.closeBreakoutRoom(r.id);
                                    onChanged();
                                  },
                                ),
                            ],
                          ),
                          onLongPress: session.canManageRooms
                              ? () => _renameRoom(context, r)
                              : null,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _createRoom(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final capCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Créer une Breakout Room'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Nom',
                  hintText: 'Design Team',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: capCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Capacité (optionnel)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Créer'),
            ),
          ],
        );
      },
    );
    if (ok != true) return;
    final cap = int.tryParse(capCtrl.text.trim());
    session.createBreakoutRoom(
      name: nameCtrl.text,
      capacity: cap != null && cap > 0 ? cap : null,
    );
    onChanged();
  }

  Future<void> _renameRoom(BuildContext context, FusionRoom room) async {
    final ctrl = TextEditingController(text: room.name);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Renommer'),
          content: TextField(controller: ctrl, autofocus: true),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
    if (ok != true) return;
    session.renameBreakoutRoom(room.id, ctrl.text);
    onChanged();
  }
}
