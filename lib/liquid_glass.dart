import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// LiquidGlass - reconstructed from cungen snapshot (liquid_glass.dart + glass.dart)
/// Pipeline: BackdropFilter(blur base) + gradient sheen overlay simulating refraction.
/// The original .frag shader is kept in assets for future FragmentProgram integration.
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    required this.child,
    this.borderRadius = 28,
    this.bezel = 0.6,
    this.refract = 5.0,
    this.magnify = 1.15,
    this.disp = 0.35,
    this.sat = 1.08,
    this.tint = const Color(0x14FFFFFF),
    this.rim = 0.35,
    this.lightDir = const Offset(-0.6, -0.8),
  });

  final Widget child;
  final double borderRadius;
  final double bezel;
  final double refract;
  final double magnify;
  final double disp;
  final double sat;
  final Color tint;
  final double rim;
  final Offset lightDir;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-lightDir.dx, -lightDir.dy),
              end: Alignment(lightDir.dx, lightDir.dy),
              colors: [
                Colors.white.withOpacity(0.22),
                Colors.white.withOpacity(0.06),
                Colors.white.withOpacity(0.14),
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
            border: Border.all(color: Colors.white.withOpacity(0.35), width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}
