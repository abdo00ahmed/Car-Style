import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';

class RoadsidePageShell extends StatelessWidget {
  const RoadsidePageShell({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.actions = const [],
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.showBackButton = false,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final List<Widget> actions;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final muted = AppThemeDark.textColor.withValues(alpha: 0.6);

    return Scaffold(
      backgroundColor: AppThemeDark.primaryColor,
      appBar: AppBar(
        backgroundColor: AppThemeDark.primaryColor,
        automaticallyImplyLeading: showBackButton,
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitle != null)
              Text(subtitle!, style: TextStyle(color: muted, fontSize: 11)),
          ],
        ),
        actions: actions,
      ),
      body: body,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }
}
