import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class BinLogsPage extends StatefulWidget {
  const BinLogsPage({super.key});
  @override
  State<BinLogsPage> createState() => _BinLogsPageState();
}

class _BinLogsPageState extends State<BinLogsPage> {
  Timer? _timer;
  Map<int, String> _logs = {};

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _load());
  }

  Future<void> _load() async {
    try {
      final logs = await ApiService.getBinLogsAll();
      if (mounted) {
        setState(() {
          for (final l in logs) {
            final lines = l.content.split('\n');
            _logs[l.logNumber] = lines.length > 17
                ? lines.sublist(lines.length - 17).join('\n')
                : l.content;
          }
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bin Logs')),
      body: GridView.builder(
        padding: const EdgeInsets.all(6),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          childAspectRatio: 0.7,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
        ),
        itemCount: 12,
        itemBuilder: (_, i) => _logCard(i + 1),
      ),
    );
  }

  Widget _logCard(int bin) {
    final content = _logs[bin] ?? 'Waiting...';
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2236),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF2D3748)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'bin_$bin.log',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3B82F6),
                ),
              ),
              const Spacer(),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.green.shade400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                content,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 7,
                  color: Color(0xFF10B981),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
