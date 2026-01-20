import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hush/navigation/app_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    // Reduced delay for faster app startup
    // Navigation happens AFTER first frame is painted
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      context.go(Routes.entry);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // HUSH logo placeholder - minimal, abstract
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFF6E6E73),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(
                child: Text(
                  '🕊️',
                  style: TextStyle(fontSize: 60),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'HUSH',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: Color(0xFFEDEDED),
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Silent presence, real conversation',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF9A9A9C),
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
