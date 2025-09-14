// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'pages/home_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate to HomePage after 2 seconds
    Future.delayed(const Duration(seconds: 5), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Get screen size
    final screenSize = MediaQuery.of(context).size;
    // Set logo size to 40% of screen width (adjust as needed)
    final logoSize = screenSize.width * 0.4;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo image with responsive size
            Image.asset(
              'assets/icons/icons.png',
              width: logoSize,
              height: logoSize,
            ),
            const SizedBox(height: 20),
            // Custom 5-dot bouncing loading indicator
            const BouncingDotsIndicator(),
          ],
        ),
      ),
    );
  }
}

class BouncingDotsIndicator extends StatefulWidget {
  const BouncingDotsIndicator({super.key});

  @override
  BouncingDotsIndicatorState createState() => BouncingDotsIndicatorState();
}

class BouncingDotsIndicatorState extends State<BouncingDotsIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    // Initialize animation controller
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    // Create staggered animations for 5 dots
    _animations = List.generate(5, (index) {
      return Tween<double>(begin: 1.0, end: 1.5).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(
            index * 0.2, // Stagger each dot by 20% of the duration
            (index * 0.2) + 0.2,
            curve: Curves.easeInOut,
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _animations[index].value,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4.0),
                width: 08.0,
                height: 08.0,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color.fromARGB(255, 255, 98, 0),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
