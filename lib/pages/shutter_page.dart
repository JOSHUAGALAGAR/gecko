import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ShutterPage extends StatefulWidget {
  const ShutterPage({super.key});
  @override
  State<ShutterPage> createState() => _ShutterPageState();
}

class _ShutterPageState extends State<ShutterPage> {
  Map<int, ShutterBin> _data = {};
  String _status = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _status = 'Loading...');
    try {
      final d = await ApiService.getShutterInfo();
      if (mounted)
        setState(() {
          _data = d;
          _status = '';
        });
    } catch (e) {
      if (mounted) setState(() => _status = 'Error: $e');
    }
  }

  Future<void> _toggle(int bin, String type, bool open) async {
    final info = type == 'refill'
        ? _data[bin]?.refill
        : type == 'upper'
        ? _data[bin]?.upper
        : _data[bin]?.lower;
    if (info == null) return;
    final state = open ? '1' : '0';
    try {
      await ApiService.controlShutter(info.ip, info.pin, state, bin, type);
      setState(() {
        info.status = open ? 'OPEN' : 'CLOSE';
      });
    } catch (e) {
      if (mounted) setState(() => _status = 'Error: $e');
    }
  }

  Future<void> _all(String type, bool open) async {
    for (final entry in _data.entries) {
      final info = type == 'refill'
          ? entry.value.refill
          : type == 'upper'
          ? entry.value.upper
          : entry.value.lower;
      if (info != null) {
        await ApiService.controlShutter(
          info.ip,
          info.pin,
          open ? '1' : '0',
          entry.key,
          type,
        );
        setState(() {
          info.status = open ? 'OPEN' : 'CLOSE';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shutter Control'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _data.isEmpty
          ? Center(child: Text(_status.isEmpty ? 'Loading...' : _status))
          : ListView(
              children: [
                _section('Refill Shutters', 'refill'),
                _section('Upper Shutters', 'upper'),
                _section('Lower Shutters', 'lower'),
              ],
            ),
    );
  }

  Widget _section(String title, String type) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFE2E8F0),
                ),
              ),
              const Spacer(),
              _smallBtn('All Open', () => _all(type, true), Colors.green),
              const SizedBox(width: 4),
              _smallBtn('All Close', () => _all(type, false), Colors.red),
            ],
          ),
        ),
        SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: 12,
            itemBuilder: (_, i) {
              final bin = i + 1;
              final info = type == 'refill'
                  ? _data[bin]?.refill
                  : type == 'upper'
                  ? _data[bin]?.upper
                  : _data[bin]?.lower;
              final status = info?.status ?? 'N/A';
              final isOpen = status == 'OPEN';
              return Container(
                width: 72,
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF161B22),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isOpen
                        ? Colors.green.shade400
                        : const Color(0xFF2D3748),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'B$bin',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3B82F6),
                      ),
                    ),
                    Text(
                      status,
                      style: TextStyle(
                        fontSize: 8,
                        color: isOpen
                            ? Colors.green.shade300
                            : Colors.red.shade300,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _miniBtn(
                          'O',
                          () => _toggle(bin, type, true),
                          Colors.green,
                        ),
                        const SizedBox(width: 2),
                        _miniBtn(
                          'C',
                          () => _toggle(bin, type, false),
                          Colors.red,
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _smallBtn(String label, VoidCallback onTap, MaterialColor color) {
    return SizedBox(
      height: 22,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          backgroundColor: color.shade800,
        ),
        onPressed: onTap,
        child: Text(label, style: const TextStyle(fontSize: 8)),
      ),
    );
  }

  Widget _miniBtn(String label, VoidCallback onTap, MaterialColor color) {
    return SizedBox(
      width: 20,
      height: 18,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: color.shade800,
        ),
        onPressed: onTap,
        child: Text(label, style: const TextStyle(fontSize: 7)),
      ),
    );
  }
}
