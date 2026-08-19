import 'package:flutter/material.dart';
import 'package:funet/core/publications/funet_publication_kind.dart';
import 'package:funet/core/theme/funet_typography.dart';

/// Petit label de type — discret, en haut de carte (composant unique FUNET).
class PublicationTypeLabel extends StatelessWidget {
  const PublicationTypeLabel({
    super.key,
    required this.kind,
    this.subtitle,
    this.padding = const EdgeInsets.only(left: 2, bottom: 6),
  });

  final FunetPublicationKind kind;

  /// Ex. `Aujourd’hui 18:42` pour un Live terminé.
  final String? subtitle;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final base = FunetTypography.labelSmall(
      color: Colors.white.withOpacity(0.38),
    ).copyWith(
      fontSize: 10.5,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.35,
      height: 1.1,
    );

    return Padding(
      padding: padding,
      child: subtitle == null || subtitle!.isEmpty
          ? Text(kind.discreteLabel, style: base)
          : Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: kind.discreteLabel, style: base),
                  TextSpan(
                    text: ' · $subtitle',
                    style: base.copyWith(
                      color: Colors.white.withOpacity(0.28),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
