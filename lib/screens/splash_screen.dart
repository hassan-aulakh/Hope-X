import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/glass.dart';
import 'projects_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _fade, _scale;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
    _fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    _scale = Tween(begin: 0.7, end: 1.0).animate(
        CurvedAnimation(parent: _c, curve: Curves.easeOutBack));
    _c.forward();
    Future.delayed(const Duration(milliseconds: 1900), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        pageBuilder: (_, __, ___) => const ProjectsScreen(),
        transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
        transitionDuration: const Duration(milliseconds: 400),
      ));
    });
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlassBg(
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: Column(children: [
              const Spacer(),
              ScaleTransition(
                scale: _scale,
                child: Container(
                  width: 96, height: 96,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                      colors: [kRed, kRed2],
                    ),
                    boxShadow: [
                      BoxShadow(color: kRed.withOpacity(0.5), blurRadius: 40, spreadRadius: 2),
                    ],
                  ),
                  child: Center(child: Text('X', style: bold(56, spacing: -2))),
                ),
              ),
              const SizedBox(height: 30),
              Text('HOPE X', style: bold(38, spacing: 2)),
              const SizedBox(height: 8),
              Text('write anywhere · build anywhere · ship anywhere',
                  style: mono(10, color: kMuted)),
              const Spacer(),
              Text('CODE.', style: bold(15, color: kRed, spacing: 3)),
              const SizedBox(height: 4),
              Text('BUILD.', style: bold(15, color: kGreen, spacing: 3)),
              const SizedBox(height: 4),
              Text('SHIP.', style: bold(15, color: kPurple, spacing: 3)),
              const SizedBox(height: 34),
              Text('2026 · HASSAN HACKER', style: mono(10, color: Colors.white38)),
              const SizedBox(height: 30),
            ]),
          ),
        ),
      ),
    );
  }
}
