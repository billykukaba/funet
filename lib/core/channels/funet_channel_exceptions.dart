/// Erreurs métier Chaînes FUNET (couche dépôt / service local).
sealed class FunetChannelException implements Exception {
  const FunetChannelException(this.message);
  final String message;

  @override
  String toString() => message;
}

class FunetChannelValidationException extends FunetChannelException {
  const FunetChannelValidationException(super.message, {this.fieldErrors = const {}});
  final Map<String, String> fieldErrors;
}

class FunetChannelNotFoundException extends FunetChannelException {
  const FunetChannelNotFoundException([super.message = 'Chaîne introuvable.']);
}

class FunetChannelForbiddenException extends FunetChannelException {
  const FunetChannelForbiddenException([
    super.message = 'Vous n’êtes pas autorisé à modifier cette Chaîne.',
  ]);
}
