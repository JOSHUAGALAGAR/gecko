import 'dart:async';
import 'package:flutter/material.dart';
import '../services/websocket_service.dart';

class VfdPage extends StatefulWidget {
  final WsService wsService;
  const VfdPage({super.key, required this.wsService});
  @override
  State<VfdPage> createState() => _VfdPageState();
}

class _VfdPageState extends State<VfdPage> {
  Map<int, VFDStatus> _vfds = {};
  StreamSubscription? _sub;
  bool _connected = false;

  static const Map<int, String> tags = {
    1: 'Screw Conveyor',
    2: 'Elevator 5',
    3: 'Drag Conveyor 21',
    4: 'Drag Conveyor 22',
    5: 'Drag Conveyor 23',
    6: 'Drag Conveyor 24',
    7: 'Elevator 6',
    8: 'Drag Conveyor 25',
  };

  @override
  void initState() {
    super.initState();
    for (int i = 1; i <= 8; i++) _vfds[i] = VFDStatus(id: i);
    _sub = widget.wsService.vfdStream.listen((v) {
      if (!mounted) return;
      setState(() {
        _vfds.addAll(v);
        _connected = true;
      });
    });
    widget.wsService.connect();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('VFD Monitor'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _connected
                        ? Colors.green.shade400
                        : Colors.red.shade400,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  _connected ? 'Live' : 'Off',
                  style: TextStyle(
                    fontSize: 11,
                    color: _connected
                        ? Colors.green.shade300
                        : Colors.red.shade300,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (_, c) {
          final cols = c.maxWidth > 900 ? 4 : (c.maxWidth > 600 ? 3 : 2);
          return GridView.builder(
            padding: EdgeInsets.all(c.maxWidth > 600 ? 16 : 8),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              childAspectRatio: 0.9,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: 8,
            itemBuilder: (_, i) => _vfdCard(i + 1),
          );
        },
      ),
    );
  }

  Widget _vfdCard(int id) {
    final v = _vfds[id]!;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(10),
        border: Border(
          left: BorderSide(
            color: v.online ? Colors.green.shade400 : Colors.red.shade400,
            width: 3,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'VFD $id',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Color(0xFF3B82F6),
                ),
              ),
              Text(
                v.online ? 'ONLINE' : 'OFFLINE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: v.online ? Colors.green.shade300 : Colors.red.shade300,
                ),
              ),
            ],
          ),
          Text(
            tags[id] ?? '',
            style: const TextStyle(fontSize: 9, color: Color(0xFF6B7280)),
          ),
          const Divider(color: Color(0xFF2D3748), height: 10),
          _param('Freq', '${v.frequency.toStringAsFixed(1)} Hz'),
          _param('Volt', '${v.voltage.toStringAsFixed(1)} V'),
          _param('Curr', '${v.current.toStringAsFixed(1)} A'),
          _param('RPM', '${v.rpm}'),
        ],
      ),
    );
  }

  Widget _param(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFFE2E8F0),
            ),
          ),
        ],
      ),
    );
  }
}
