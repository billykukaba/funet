import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/features/home/presentation/abonner/abonner_premium_surfaces.dart';
import 'package:funet/features/home/presentation/theme/home_funet_signature.dart';

/// Recherche premium — S’abonner uniquement.
///
/// Même logique que [FunetSearchBar] (saisie / clear / focus) ;
/// présentation Abonner sans modifier le composant global.
class AbonnerSearchField extends StatefulWidget {
  const AbonnerSearchField({
    super.key,
    this.controller,
    this.hintText = 'Rechercher un utilisateur…',
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.enabled = true,
  });

  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final bool enabled;

  @override
  State<AbonnerSearchField> createState() => _AbonnerSearchFieldState();
}

class _AbonnerSearchFieldState extends State<AbonnerSearchField> {
  late final TextEditingController _controller;
  late final FocusNode _focus;
  var _ownsController = false;
  var _focused = false;
  var _hasText = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _hasText = _controller.text.isNotEmpty;
    _controller.addListener(_onText);
    _focus = FocusNode()..addListener(_onFocus);
  }

  @override
  void dispose() {
    _controller.removeListener(_onText);
    _focus.removeListener(_onFocus);
    _focus.dispose();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  void _onText() {
    final has = _controller.text.isNotEmpty;
    if (has != _hasText) setState(() => _hasText = has);
  }

  void _onFocus() {
    if (_focus.hasFocus != _focused) {
      setState(() => _focused = _focus.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final motion = HomeFunetSignature.interactionDuration(context);
    final curve = HomeFunetSignature.interactionCurve(context);
    final border = _focused
        ? AbonnerPremiumSurfaces.hairlineAccent
        : AbonnerPremiumSurfaces.hairline;
    final fill = _focused
        ? AbonnerPremiumSurfaces.searchFillFocused
        : AbonnerPremiumSurfaces.searchFill;

    return Semantics(
      textField: true,
      label: widget.hintText,
      child: AnimatedContainer(
        duration: motion,
        curve: curve,
        height: AbonnerPremiumSurfaces.searchHeight,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AbonnerPremiumSurfaces.searchRadius),
          border: Border.all(
            color: border,
            width: _focused ? 0.9 : 0.55,
          ),
          boxShadow: _focused
              ? HomeFunetSignature.glowShadows(0.12)
              : AbonnerPremiumSurfaces.chromeDepth(strength: 0.4),
        ),
        child: TextField(
          controller: _controller,
          focusNode: _focus,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          style: TextStyle(
            color: AbonnerPremiumSurfaces.titleColor,
            fontSize: 14.5,
            letterSpacing: 0.1,
            height: 1.2,
          ),
          cursorColor: FunetColorRoles.activeIndicator,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: FunetSpacing.s,
              vertical: 12,
            ),
            hintText: widget.hintText,
            hintStyle: TextStyle(
              color: AbonnerPremiumSurfaces.searchHint,
              fontSize: 14.5,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.1,
            ),
            prefixIcon: FunetIcon(
              FunetSymbols.search,
              size: 20,
              color: _focused
                  ? FunetColorRoles.neutralIcon.withOpacity(0.92)
                  : FunetColorRoles.neutralIcon.withOpacity(0.72),
              weight: 500,
            ),
            suffixIcon: _hasText
                ? IconButton(
                    tooltip: 'Effacer',
                    onPressed: () {
                      _controller.clear();
                      widget.onChanged?.call('');
                      setState(() {});
                    },
                    icon: FunetIcon(
                      FunetSymbols.close,
                      size: 18,
                      color: FunetColorRoles.neutralIcon.withOpacity(0.78),
                      weight: 500,
                    ),
                  )
                : null,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
        ),
      ),
    );
  }
}
