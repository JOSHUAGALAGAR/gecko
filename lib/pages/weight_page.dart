import 'dart:async';
import 'package:flutter/material.dart';
import '../services/websocket_service.dart';

class WeightPage extends StatefulWidget {
  final WsService wsService;
  const WeightPage({super.key, required this.wsService});
  @override
  State<WeightPage> createState() => _WeightPageState();
}

class _WeightPageState extends State<WeightPage> {
  final Map<int, List<WsWeightReading>> _binReadings = {};
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    for (int i = 1; i <= 12; i++) _binReadings[i] = [];
    _sub = widget.wsService.weightStream.listen((r) {
      if (!mounted || r.binNumber == null) return;
      setState(() {
        _binReadings[r.binNumber!]!.insert(0, r);
        if (_binReadings[r.binNumber!]!.length > 9)
          _binReadings[r.binNumber!]!.removeLast();
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weight Monitor')),
      body: LayoutBuilder(
        builder: (_, c) {
          final cols = c.maxWidth > 900 ? 4 : (c.maxWidth > 600 ? 3 : 2);
          return Padding(
            padding: const EdgeInsets.all(8),
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                childAspectRatio: 1.0,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: 12,
              itemBuilder: (_, i) => _binCard(i + 1),
            ),
          );
        },
      ),
    );
  }

  Widget _binCard(int bin) {
    final readings = _binReadings[bin] ?? [];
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
          Text(
            'Bin $bin',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3B82F6),
            ),
          ),
          const Divider(color: Color(0xFF2D3748), height: 8),
          Expanded(
            child: readings.isEmpty
                ? const Center(
                    child: Text(
                      'Waiting...',
                      style: TextStyle(fontSize: 10, color: Color(0xFF6B7280)),
                    ),
                  )
                : ListView(
                    children: readings
                        .map(
                          (r) => Text(
                            '${r.date.substring(11, 19)} - ${r.data}',
                            style: const TextStyle(
                              fontSize: 9,
                              color: Color(0xFF10B981),
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}
