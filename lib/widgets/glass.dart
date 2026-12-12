import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme.dart';

class Glass extends StatelessWidget {
  final Widget child;
  final double radius, blur;
  final EdgeInsets padding;
  final Color? tint;
  final Color? border;

  const Glass({
    super.key, required this.child,
    this.radius = 24, this.blur = 22,
    this.padding = const EdgeInsets.all(16),
    this.tint, this.border,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: (tint ?? Colors.white).withOpacity(0.06),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: border ?? const Color(0x24FFFFFF)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 30, offset: const Offset(0, 12),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class GlassBg extends StatelessWidget {
  final Widget child;
  const GlassBg({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Container(decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xFF0B0B10), Color(0xFF07070B)],
      ))),
      Positioned(top: -140, left: -100, child: _blob(kRed, 320)),
      Positioned(bottom: -160, right: -120, child: _blob(kPurple, 340)),
      Positioned(top: 300, right: -100, child: _blob(kGreen, 200, opacity: 0.14)),
      child,
    ]);
  }

  Widget _blob(Color c, double s, {double opacity = 0.32}) => Container(
    width: s, height: s,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [c.withOpacity(opacity), Colors.transparent]),
    ),
  );
}

class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, this.size = 46});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: const LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [kRed, kRed2],
        ),
        boxShadow: [
          BoxShadow(color: kRed.withOpacity(0.4), blurRadius: 22, spreadRadius: 1),
        ],
      ),
      child: Center(
        child: Text('X', style: bold(size * 0.55, spacing: -1)),
      ),
    );
  }
}
