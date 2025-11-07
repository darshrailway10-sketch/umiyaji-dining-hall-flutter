import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/helpers/session_helper.dart';
import '../core/helpers/navigation_helper.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(seconds: 1));
    
    final isLoggedIn = await SessionHelper.isLoggedIn();
    
    if (isLoggedIn) {
      // User was logged in, but we'll redirect to login for simplicity
      // In a real app, you'd restore the user data and navigate to appropriate dashboard
      await SessionHelper.clearSession();
    }
    
    NavigationHelper.pushAndClearStack(const LoginScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant,
              size: 80,
              color: AppColors.primary,
            ),
            SizedBox(height: 20),
            Text(
              'Dining Hall',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 40),
            CircularProgressIndicator(
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}