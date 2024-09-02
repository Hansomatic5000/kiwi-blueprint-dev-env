// lib/core/presentation/dynamic_screen.dart
import 'package:flutter/material.dart';

class DynamicScreen extends StatelessWidget {
  final String title;
  final Widget content;

  const DynamicScreen({
    Key? key, // Add a 'key' parameter
    required this.title,
    required this.content,
  }) : super(key: key); // Pass the 'key' to the super constructor

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: content,
    );
  }
}