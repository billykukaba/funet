import 'package:flutter/material.dart';
import 'package:funet/core/branding/funet_brand_assets.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/features/splash/presentation/funet_splash_page.dart';

/// Affiche le splash, prépare [child] en arrière-plan, puis fade fluide.
class FunetSplashGate extends StatefulWidget {
  const FunetSplashGate({super.key, required this.child});

  final Widget child;

  @override
  State<FunetSplashGate> createState() => _FunetSplashGateState();
}

class _FunetSplashGateState extends State<FunetSplashGate> {
  var _appReady = false;
  var _splashVisible = true;
  var _splashOpacity = 1.0;
  var _removeSplash = false;

  static const _fadeOut = Duration(milliseconds: 480);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepareApp());
  }

  Future<void> _prepareApp() async {
    if (!mounted) return;

    try {
      await precacheImage(
        const AssetImage(FunetBrandAssets.officialLogo),
        context,
      );
    } catch (_) {
      // Continuer même si le precache échoue.
    }

    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;

    setState(() => _appReady = true);
  }

  void _onSplashFinished() {
    if (!mounted || !_splashVisible) return;
    // Différer : onFinished peut arriver pendant le build du splash.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_splashVisible) return;
      setState(() => _splashOpacity = 0);
    });
  }

  void _onFadeEnd() {
    if (!mounted || _splashOpacity > 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _splashOpacity > 0) return;
      setState(() {
        _splashVisible = false;
        _removeSplash = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: FunetColors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Monté dès le départ pour éviter écran blanc / flash au reveal.
          widget.child,
          if (!_removeSplash)
            IgnorePointer(
              ignoring: !_splashVisible || _splashOpacity < 0.05,
              child: AnimatedOpacity(
                opacity: _splashOpacity,
                duration: _fadeOut,
                curve: Curves.easeOutCubic,
                onEnd: _onFadeEnd,
                child: FunetSplashPage(
                  isAppReady: _appReady,
                  onFinished: _onSplashFinished,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
