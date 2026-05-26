import 'dart:async';
import 'package:flutter/material.dart';

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});
  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  String _time = '';

  @override
  void initState() {
    super.initState();
    _time = DateTime.now().toIso8601String();
    Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _time = DateTime.now().toIso8601String());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demo')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.note_outlined, size: 64, color: Color(0xFF3B82F6)),
            const SizedBox(height: 16),
            const Text(
              'Welcome DEMO page!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFFE2E8F0),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This is an example page for creating new pages.',
              style: const TextStyle(color: Color(0xFF94A3B8)),
            ),
            const SizedBox(height: 16),
            Text(
              'Current time: $_time',
              style: const TextStyle(fontSize: 14, color: Color(0xFF3B82F6)),
            ),
          ],
        ),
      ),
    );
  }
}
