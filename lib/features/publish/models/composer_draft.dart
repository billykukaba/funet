import 'dart:typed_data';

import 'package:funet/core/models/post_models.dart';
import 'package:funet/features/publish/models/publish_type.dart';

/// Visibilité d’une publication (mock / intégration future).
enum ComposerVisibility {
  public,
  friends,
  followers,
  onlyMe,
}

extension ComposerVisibilityX on ComposerVisibility {
  String get label => switch (this) {
        ComposerVisibility.public => 'Public',
        ComposerVisibility.friends => 'Amis',
        ComposerVisibility.followers => 'Abonnés',
        ComposerVisibility.onlyMe => 'Moi uniquement',
      };

  String get semanticsLabel => 'Visibilité : $label';
}

/// Qui peut répondre (mock / intégration future).
enum ComposerReplyPermission {
  everyone,
  followers,
  mentioned,
  disabled,
}

extension ComposerReplyPermissionX on ComposerReplyPermission {
  String get label => switch (this) {
        ComposerReplyPermission.everyone => 'Tout le monde peut répondre',
        ComposerReplyPermission.followers => 'Mes abonnés peuvent répondre',
        ComposerReplyPermission.mentioned => 'Personnes mentionnées uniquement',
        ComposerReplyPermission.disabled => 'Réponses désactivées',
      };

  String get shortLabel => switch (this) {
        ComposerReplyPermission.everyone => 'Tout le monde',
        ComposerReplyPermission.followers => 'Abonnés',
        ComposerReplyPermission.mentioned => 'Mentions',
        ComposerReplyPermission.disabled => 'Désactivées',
      };
}

/// Pièce jointe locale (aperçu mock, sans upload Firebase).
class ComposerAttachment {
  const ComposerAttachment({
    required this.id,
    required this.kind,
    this.bytes,
    this.name,
    this.durationLabel,
  });

  final String id;
  final ComposerAttachmentKind kind;
  final Uint8List? bytes;
  final String? name;
  final String? durationLabel;
}

enum ComposerAttachmentKind { photo, video, audio }

/// Brouillon du compositeur FUNET.
class ComposerDraft {
  const ComposerDraft({
    this.text = '',
    this.selectedType,
    this.visibility = ComposerVisibility.public,
    this.replyPermission = ComposerReplyPermission.everyone,
    this.attachments = const [],
    this.locationLabel,
    this.fuTextAesthetic,
  });

  final String text;
  final PublishType? selectedType;
  final ComposerVisibility visibility;
  final ComposerReplyPermission replyPermission;
  final List<ComposerAttachment> attachments;
  final String? locationLabel;

  /// Présentation Futexte choisie — `null` = style par défaut.
  final FuTextAesthetic? fuTextAesthetic;

  static const int maxCharacters = 3000;
  static const int fuwriteMaxCharacters = 5000;

  int get characterLimit =>
      selectedType == PublishType.fuText ? fuwriteMaxCharacters : maxCharacters;

  bool get hasText => text.trim().isNotEmpty;

  bool get hasMedia => attachments.isNotEmpty;

  bool get canPublish {
    if (text.trim().length > characterLimit) return false;
    return hasText || hasMedia || selectedType == PublishType.fuText && hasText;
  }

  ComposerDraft copyWith({
    String? text,
    PublishType? selectedType,
    bool clearType = false,
    ComposerVisibility? visibility,
    ComposerReplyPermission? replyPermission,
    List<ComposerAttachment>? attachments,
    String? locationLabel,
    bool clearLocation = false,
    FuTextAesthetic? fuTextAesthetic,
    bool clearFuTextAesthetic = false,
  }) {
    return ComposerDraft(
      text: text ?? this.text,
      selectedType: clearType ? null : (selectedType ?? this.selectedType),
      visibility: visibility ?? this.visibility,
      replyPermission: replyPermission ?? this.replyPermission,
      attachments: attachments ?? this.attachments,
      locationLabel:
          clearLocation ? null : (locationLabel ?? this.locationLabel),
      fuTextAesthetic: clearFuTextAesthetic
          ? null
          : (fuTextAesthetic ?? this.fuTextAesthetic),
    );
  }
}
