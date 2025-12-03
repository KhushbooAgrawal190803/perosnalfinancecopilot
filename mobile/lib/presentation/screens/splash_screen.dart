import 'package:flutter/material.dart';
import 'package:finance_copilot/presentation/theme/app_theme.dart';
import 'package:finance_copilot/data/local/storage_service.dart';
import 'package:finance_copilot/presentation/widgets/app_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted) return;
    
    final isOnboardingCompleted = await StorageService.isOnboardingCompleted();
    final token = await StorageService.getToken();
    
    if (!isOnboardingCompleted) {
      Navigator.of(context).pushReplacementNamed('/onboarding');
    } else if (token != null) {
      Navigator.of(context).pushReplacementNamed('/dashboard');
    } else {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: Center(
        child: AppLogo(size: 100, showText: true),
      ),
    );
  }
}

