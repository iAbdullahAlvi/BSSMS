import 'package:flutter/material.dart';

// The colour scheme follows the design documented in Part 2.
const navy = Color(0xFF102631);
const teal = Color(0xFF28788A);
const orange = Color(0xFFE99A49);
const paper = Color(0xFFF4F6F5);

AppBar baseerahHeader(String screen) => AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Baseerah', style: TextStyle(fontWeight: FontWeight.bold)),
          Text(screen, style: const TextStyle(fontSize: 12, color: Colors.white70)),
        ],
      ),
      backgroundColor: navy,
      foregroundColor: Colors.white,
      toolbarHeight: 70,
    );

// Common responsive layout: scrollable on small screens, centred on desktop.
class ScreenBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ScreenBody({super.key, required this.child, this.maxWidth = 600});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: child,
          ),
        ),
      ),
    );
  }
}

// A reusable card with spacing and a subtle outline.
class Panel extends StatelessWidget {
  final Widget child;
  const Panel({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFE1E7E6)),
        ),
        child: Padding(padding: const EdgeInsets.all(20), child: child),
      );
}

class Brand extends StatelessWidget {
  final bool light;
  const Brand({super.key, this.light = false});

  @override
  Widget build(BuildContext context) {
    final color = light ? Colors.white : navy;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: light ? Colors.white.withAlpha(24) : const Color(0xFFE4F0F0),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(Icons.layers_rounded, size: 37, color: light ? orange : teal),
        ),
        const SizedBox(height: 12),
        Text('Baseerah', style: TextStyle(
          color: color, fontSize: 29, fontWeight: FontWeight.bold)),
        Text('Software Subscription Management System',
          textAlign: TextAlign.center,
          style: TextStyle(color: light ? Colors.white70 : teal, fontSize: 13)),
      ],
    );
  }
}

// The actual packaged background image is reused on the splash and access pages.
class TechBackground extends StatelessWidget {
  final Widget child;
  const TechBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/background.png', fit: BoxFit.cover),
          Container(color: navy.withAlpha(75)),
          child,
        ],
      );
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  const PrimaryButton({super.key, required this.label, required this.icon,
    required this.onPressed});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(label),
        ),
      );
}
