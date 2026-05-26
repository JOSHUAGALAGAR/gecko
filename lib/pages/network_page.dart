import 'package:flutter/material.dart';
import '../services/api_service.dart';

class NetworkPage extends StatefulWidget {
  const NetworkPage({super.key});
  @override
  State<NetworkPage> createState() => _NetworkPageState();
}

class _NetworkPageState extends State<NetworkPage> {
  List<NetworkDevice> _devices = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await ApiService.getNetworkStatus();
      if (mounted)
        setState(() {
          _devices = d;
          _loading = false;
        });
    } catch (e) {
      if (mounted)
        setState(() {
          _error = e.toString();
          _loading = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Network Status'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            )
          : LayoutBuilder(builder: (_, c) => _buildContent(c)),
    );
  }

  Widget _buildContent(BoxConstraints c) {
    final online = _devices.where((d) => d.isOnline).length;
    final rate = _devices.isEmpty
        ? 0
        : (online * 100 / _devices.length).round();
    final isWide = c.maxWidth > 500;

    return ListView(
      padding: EdgeInsets.all(c.maxWidth > 600 ? 16 : 8),
      children: [
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            _stat('Total', '${_devices.length}', Colors.blue, c.maxWidth),
            _stat('Online', '$online', Colors.green, c.maxWidth),
            _stat(
              'Offline',
              '${_devices.length - online}',
              Colors.red,
              c.maxWidth,
            ),
            _stat('Rate', '$rate%', Colors.amber, c.maxWidth),
          ],
        ),
        const SizedBox(height: 12),
        ..._grouped(isWide),
      ],
    );
  }

  Widget _stat(
    String label,
    String value,
    MaterialColor color,
    double parentWidth,
  ) {
    final w = parentWidth > 500
        ? (parentWidth - 12) / 4
        : (parentWidth - 12) / 2;
    return Container(
      width: w > 120 ? null : w,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: color.shade300,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
          ),
        ],
      ),
    );
  }

  List<Widget> _grouped(bool isWide) {
    final groups = <String, List<NetworkDevice>>{};
    for (final d in _devices) {
      final key =
          d.category + (d.subcategory != null ? ' - ${d.subcategory}' : '');
      groups.putIfAbsent(key, () => []).add(d);
    }
    return groups.entries.map((entry) {
      final on = entry.value.where((d) => d.isOnline).length;
      return Card(
        color: const Color(0xFF161B22),
        margin: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    entry.key,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFE2E8F0),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$on/${entry.value.length}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green.shade300,
                    ),
                  ),
                ],
              ),
              const Divider(color: Color(0xFF2D3748)),
              ...entry.value.map(
                (d) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: d.isOnline
                              ? Colors.green.shade400
                              : Colors.red.shade400,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (d.bin != null)
                        Text(
                          'B${d.bin}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF3B82F6),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          d.ipAddress,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF94A3B8),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isWide && d.ping != null) ...[
                        const Spacer(),
                        Text(
                          '${d.ping}ms',
                          style: TextStyle(
                            fontSize: 11,
                            color: d.isOnline
                                ? Colors.green.shade300
                                : Colors.red.shade300,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }
}
