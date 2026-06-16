import 'package:flutter/material.dart';
import 'package:fitmate360/core/constants/asset_constants.dart';

/// A per-screen background override widget.
///
/// The global background is already injected app-wide through
/// [MaterialApp.router]'s `builder` in `main.dart`. Use [BackgroundWrapper]
/// only when a specific screen needs to:
///   - Disable the global background  (`isEnabled: false`)
///   - Apply a custom gradient overlay different from the global one
///
/// ### Basic usage (transparent passthrough):
/// ```dart
/// BackgroundWrapper(child: Scaffold(...))
/// ```
///
/// ### Disable background for a specific screen:
/// ```dart
/// BackgroundWrapper(isEnabled: false, child: Scaffold(...))
/// ```
///
/// ### Custom per-screen gradient:
/// ```dart
/// BackgroundWrapper(
///   overlayColors: [Colors.purple.withOpacity(0.4), Colors.transparent],
///   child: Scaffold(...),
/// )
/// ```
class BackgroundWrapper extends StatelessWidget {
  /// The main content of the screen.
  final Widget child;

  /// Set to `false` to disable the background for this screen.
  /// The [child] is returned as-is (no Stack, no image). Defaults to `true`.
  final bool isEnabled;

  /// Optional gradient overlay colors painted over the background image.
  /// When `null`, no overlay is added. Provide at least two [Color] values.
  final List<Color>? overlayColors;

  /// Start alignment of the gradient. Defaults to [Alignment.topCenter].
  final AlignmentGeometry gradientBegin;

  /// End alignment of the gradient. Defaults to [Alignment.bottomCenter].
  final AlignmentGeometry gradientEnd;

  /// Wraps [child] in a [SafeArea] when `true`. Defaults to `false`.
  final bool useSafeArea;

  const BackgroundWrapper({
    super.key,
    required this.child,
    this.isEnabled = true,
    this.overlayColors,
    this.gradientBegin = Alignment.topCenter,
    this.gradientEnd = Alignment.bottomCenter,
    this.useSafeArea = false,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedChild = useSafeArea ? SafeArea(child: child) : child;

    // Disabled: just render the child (global background still shows through).
    if (!isEnabled) return resolvedChild;

    final brightness = Theme.of(context).brightness;
    final backgroundImage = brightness == Brightness.dark
        ? AssetConstants.backgroundDark
        : AssetConstants.backgroundLight;

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // ── Background Image ─────────────────────────────────────────────
          Positioned.fill(
            child: Image.asset(
              backgroundImage,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),

          // ── Custom Gradient Overlay (optional) ───────────────────────────
          if (overlayColors != null)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: gradientBegin,
                    end: gradientEnd,
                    colors: overlayColors!,
                  ),
                ),
              ),
            ),

          // ── Screen Content ───────────────────────────────────────────────
          Positioned.fill(child: resolvedChild),
        ],
      ),
    );
  }
}

