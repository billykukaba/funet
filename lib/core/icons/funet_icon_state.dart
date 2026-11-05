/// État visuel d’une icône FUNET.
///
/// Active / inactive partagent la même géométrie.
/// Seuls couleur et contraste changent.
enum FunetIconState {
  inactive,
  active,
}

extension FunetIconStateX on FunetIconState {
  bool get isActive => this == FunetIconState.active;
}
