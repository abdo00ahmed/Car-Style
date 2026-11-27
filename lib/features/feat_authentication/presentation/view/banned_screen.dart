import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';

class BannedScreen extends StatelessWidget {
  final String reason;

  const BannedScreen({super.key, required this.reason});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeDark.primaryColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            color: AppThemeDark.itemColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.block, color: AppThemeDark.redColor, size: 64),
                  const SizedBox(height: 20),
                  Text(
                    'Account Banned',
                    style: TextStyle(
                      color: AppThemeDark.textColor,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    reason,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppThemeDark.textColor.withOpacity(0.8),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppThemeDark.redColor,
                      minimumSize: const Size(180, 48),
                    ),
                    onPressed: () {
                      Navigator.of(
                        context,
                      ).pushNamedAndRemoveUntil('/login', (route) => false);
                    },
                    child: const Text('Back to login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
