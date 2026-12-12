import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/glass.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('about', style: bold(18))),
      extendBodyBehindAppBar: true,
      body: GlassBg(
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.all(20), children: [
            const SizedBox(height: 8),
            Center(child: Container(
              width: 92, height: 92,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [kRed, kRed2],
                ),
                boxShadow: [
                  BoxShadow(color: kRed.withOpacity(0.45), blurRadius: 36),
                ],
              ),
              child: Center(child: Text('X', style: bold(52, spacing: -2))),
            )),
            const SizedBox(height: 20),
            Center(child: Text('HOPE X', style: bold(30, spacing: 2))),
            const SizedBox(height: 6),
            Center(child: Text('v1.0', style: mono(11, color: kMuted))),
            const SizedBox(height: 30),
            Glass(child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 22),
              child: Column(children: [
                Text('CODE.', style: bold(20, color: kRed, spacing: 4)),
                const SizedBox(height: 6),
                Text('BUILD.', style: bold(20, color: kGreen, spacing: 4)),
                const SizedBox(height: 6),
                Text('SHIP.', style: bold(20, color: kPurple, spacing: 4)),
              ]),
            )),
            const SizedBox(height: 16),
            Glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('what it does', style: bold(14)),
              const SizedBox(height: 8),
              Text(
                'HOPE X tumhare phone ko ek chhota IDE banata hai. naya project, files, folders, code — sab phone se. zip banao, github pe ek click push karo, aur github actions khud apk build karke bhejta hai.',
                style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.7),
              ),
            ])),
            const SizedBox(height: 14),
            Glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('developer', style: bold(14)),
              const SizedBox(height: 8),
              Row(children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: kRed.withOpacity(0.15),
                  ),
                  child: const Icon(Icons.code_rounded, size: 16, color: kRed),
                ),
                const SizedBox(width: 10),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('HASSAN HACKER', style: bold(13)),
                  Text('2026', style: mono(10, color: kMuted)),
                ]),
              ]),
            ])),
            const SizedBox(height: 30),
            Center(child: Text('© 2026 HASSAN HACKER',
                style: mono(10, color: Colors.white24))),
            const SizedBox(height: 8),
            Center(child: Text('write anywhere · build anywhere · ship anywhere',
                style: mono(9, color: Colors.white24))),
            const SizedBox(height: 30),
          ]),
        ),
      ),
    );
  }
}
