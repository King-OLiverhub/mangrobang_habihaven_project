import 'package:flutter/material.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key, required this.destination});

  final Widget destination;

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  final Color purple = const Color(0xFF7655A6);
  final Color cream = const Color(0xFFFFFAF3);

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => widget.destination),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App Logo
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                color: const Color(0xFFE9DDF5),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Icon(Icons.checkroom_rounded, size: 75, color: purple),
            ),

            const SizedBox(height: 25),

            // App Name
            Text(
              'HabiHaven',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: purple,
                letterSpacing: 1,
              ),
            ),

            const SizedBox(height: 8),

            // Tagline
            const Text(
              'Made to fit your story.',
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF806F91),
                letterSpacing: 0.5,
              ),
            ),

            const SizedBox(height: 45),

            // Loading Indicator
            SizedBox(
              height: 30,
              width: 30,
              child: CircularProgressIndicator(strokeWidth: 3, color: purple),
            ),

            const SizedBox(height: 15),

            Text(
              'Preparing your style experience...',
              style: TextStyle(
                fontSize: 13,
                color: purple.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
