import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_component_tokens.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/theme/funet_surfaces.dart';

/// Barre de recherche FUNET unifiée.
class FunetSearchBar extends StatefulWidget {
  const FunetSearchBar({
    super.key,
    this.controller,
    this.hintText = 'Rechercher…',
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
  State<FunetSearchBar> createState() => _FunetSearchBarState();
}

class _FunetSearchBarState extends State<FunetSearchBar> {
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
    return AnimatedContainer(
      duration: FunetMotion.duration(context, FunetMotion.standard),
      curve: FunetMotion.curve(context),
      height: FunetComponentTokens.inputHeight,
      decoration: BoxDecoration(
        color: _focused
            ? FunetSurfaces.translucentStrong
            : FunetSurfaces.translucent,
        borderRadius: FunetRadius.searchBorder,
        border: Border.all(
          color: _focused
              ? FunetColorRoles.activeNavBorder.withOpacity(0.85)
              : FunetSurfaces.hairline,
          width: _focused ? 1.2 : 1,
        ),
        boxShadow: _focused ? FunetShadows.low : null,
      ),
      child: TextField(
        controller: _controller,
        focusNode: _focus,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        style:
            const TextStyle(color: FunetColorRoles.textPrimary, fontSize: 15),
        cursorColor: FunetColorRoles.activeIndicator,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: FunetSpacing.s,
            vertical: 12,
          ),
          hintText: widget.hintText,
          hintStyle: TextStyle(color: FunetColorRoles.tertiaryText),
          prefixIcon: const FunetIcon(
            FunetSymbols.search,
            color: FunetColorRoles.neutralIcon,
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
                  icon: const FunetIcon(
                    FunetSymbols.close,
                    size: 20,
                    color: FunetColorRoles.neutralIcon,
                    weight: 500,
                  ),
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }
}
