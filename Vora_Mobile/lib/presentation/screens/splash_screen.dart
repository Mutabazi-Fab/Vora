import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Shown only while `AuthBloc` is restoring a persisted session
/// (`AuthStatus.unknown`); the router redirects away as soon as that
/// resolves to authenticated/unauthenticated.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.lightMint,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.directions_car_filled, size: 56, color: AppColors.forestTeal),
            SizedBox(height: 16),
            Text(
              'Vora',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.forestTeal,
              ),
            ),
            SizedBox(height: 24),
            CircularProgressIndicator(color: AppColors.emerald),
          ],
        ),
      ),
    );
  }
}
