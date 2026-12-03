import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../../core/theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});
  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1900), () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 112,
                width: 112,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(34),
                  border: Border.all(color: AppColors.border),
                ),
                padding: const EdgeInsets.all(15),
                child: Lottie.asset('assets/animations/sewing.json', repeat: true),
              ),
              const SizedBox(height: 22),
              const Text('TAILOR WALA', style: TextStyle(fontSize: 24, letterSpacing: 3, fontWeight: FontWeight.w900, color: AppColors.deepBrown)),
              const SizedBox(height: 7),
              const Text('Every stitch, perfectly managed', style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ),
      );
}
