import 'package:flutter/material.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/admin_screen/admin_welcome_content.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Screen')),
      body: const AdminWelcomeContent(),
    );
  }
}
