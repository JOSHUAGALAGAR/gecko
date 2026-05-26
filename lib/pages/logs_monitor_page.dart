import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class LogsMonitorPage extends StatefulWidget {
  const LogsMonitorPage({super.key});
  @override
  State<LogsMonitorPage> createState() => _LogsMonitorPageState();
}

class _LogsMonitorPageState extends State<LogsMonitorPage> {
  WebSocketChannel? _channel;
  bool _connected = false;
  final List<Map<String, dynamic>> _all = [];
  final List<Map<String, dynamic>> _filtered = [];
  String _filterIp = '';
  final TextEditingController _ipCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _connect();
  }

  void _connect() {
    _channel?.sink.close();
    try {
      _channel = WebSocketChannel.connect(Uri.parse('ws://10.108.0.8:8080'));
      _channel!.stream.listen(
        (data) {
          try {
            final msg = json.decode(data as String) as Map<String, dynamic>;
            if (!mounted) return;
            setState(() {
              _all.insert(0, msg);
              if (_all.length > 200) _all.removeLast();
              if (_filterIp.isNotEmpty &&
                  (msg['ip']?.toString() ?? '') == _filterIp) {
                _filtered.insert(0, msg);
                if (_filtered.length > 200) _filtered.removeLast();
              }
              _connected = true;
            });
          } catch (_) {}
        },
        onDone: () => setState(() => _connected = false),
        onError: (_) => setState(() => _connected = false),
      );
    } catch (_) {}
  }

  void _applyFilter() {
    setState(() {
      _filterIp = _ipCtrl.text.trim();
      _filtered.clear();
      if (_filterIp.isNotEmpty) {
        for (final m in _all) {
          if ((m['ip']?.toString() ?? '') == _filterIp) _filtered.add(m);
        }
      }
    });
  }

  @override
  void dispose() {
    _channel?.sink.close();
    _ipCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Logs'),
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ipCtrl,
                    decoration: const InputDecoration(
                      isDense: true,
                      hintText: 'Filter by IP...',
                      border: OutlineInputBorder(),
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                const SizedBox(width: 6),
                ElevatedButton(
                  onPressed: _applyFilter,
                  child: const Text('Filter', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: (_filterIp.isEmpty ? _all : _filtered).length,
              itemBuilder: (_, i) {
                final m = (_filterIp.isEmpty ? _all : _filtered)[i];
                final ip = m['ip']?.toString() ?? '';
                final data = m['data']?.toString() ?? '';
                final date = m['date']?.toString() ?? '';
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Color(0xFF2D3748), width: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        date.length > 8 ? date.substring(11, 19) : date,
                        style: const TextStyle(
                          fontSize: 9,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        ip,
                        style: const TextStyle(
                          fontSize: 9,
                          color: Color(0xFF3B82F6),
                        ),
                      ),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          data,
                          style: const TextStyle(
                            fontSize: 9,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
