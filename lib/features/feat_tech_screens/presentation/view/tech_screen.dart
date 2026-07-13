import 'package:flutter/material.dart';

class TechScreen extends StatelessWidget {
  const TechScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tech Screen')),
      body: const Center(child: Text('Welcome to the Tech Screen!')),
    );
  }
}
