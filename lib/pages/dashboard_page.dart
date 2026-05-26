import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart' as api;
import '../services/websocket_service.dart';

class DashboardPage extends StatefulWidget {
  final WsService wsService;
  const DashboardPage({super.key, required this.wsService});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final List<WsWeightReading> _readings = [];
  StreamSubscription? _weightSub;
  StreamSubscription? _vfdSub;
  Map<int, VFDStatus> _vfds = {};
  Map<int, bool> _processes = {};
  Timer? _poller;

  @override
  void initState() {
    super.initState();
    _weightSub = widget.wsService.weightStream.listen((r) {
      if (!mounted) return;
      setState(() {
        _readings.insert(0, r);
        if (_readings.length > 20) _readings.removeLast();
      });
    });
    _vfdSub = widget.wsService.vfdStream.listen((v) {
      if (!mounted) return;
      setState(() => _vfds.addAll(v));
    });
    _poll();
    _poller = Timer.periodic(const Duration(seconds: 10), (_) => _poll());
  }

  Future<void> _poll() async {
    try {
      final p = await api.ApiService.getBinProcesses();
      if (mounted) setState(() => _processes = p);
    } catch (_) {}
  }

  @override
  void dispose() {
    _weightSub?.cancel();
    _vfdSub?.cancel();
    _poller?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 600;
          return ListView(
            padding: EdgeInsets.all(isWide ? 16 : 8),
            children: [
              _card('VFD Status', _vfdSummary(constraints)),
              SizedBox(height: isWide ? 16 : 8),
              _card('Bin Processes', _processGrid(constraints)),
              SizedBox(height: isWide ? 16 : 8),
              _card('Live Weights', _weightList()),
            ],
          );
        },
      ),
    );
  }

  Widget _card(String title, Widget child) {
    return Card(
      color: const Color(0xFF161B22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }

  Widget _vfdSummary(BoxConstraints c) {
    final on = _vfds.values.where((v) => v.online).length;
    final loaded = _vfds.values.where((v) => v.current > 0.5).length;
    final isWide = c.maxWidth > 400;
    return isWide
        ? Row(
            children: [
              _statBox('Online VFDs', '$on/8', Colors.green),
              const SizedBox(width: 8),
              _statBox('Active Load', '$loaded', Colors.blue),
            ],
          )
        : Column(
            children: [
              _statBox('Online VFDs', '$on/8', Colors.green),
              const SizedBox(height: 8),
              _statBox('Active Load', '$loaded', Colors.blue),
            ],
          );
  }

  Widget _statBox(String label, String value, MaterialColor color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color.shade300,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _processGrid(BoxConstraints c) {
    final crossAxisCount = c.maxWidth > 600 ? 6 : (c.maxWidth > 400 ? 4 : 3);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 1.2,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemCount: 12,
      itemBuilder: (_, i) {
        final bin = i + 1;
        final on = _processes[bin] ?? false;
        return Container(
          decoration: BoxDecoration(
            color: (on ? Colors.green : Colors.red).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.circle,
                size: 8,
                color: on ? Colors.green.shade400 : Colors.red.shade400,
              ),
              Text(
                'B$bin',
                style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _weightList() {
    if (_readings.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: Text('Waiting...', style: TextStyle(color: Color(0xFF6B7280))),
        ),
      );
    }
    return Column(
      children: _readings
          .take(10)
          .map(
            (r) => ListTile(
              dense: true,
              leading: const Icon(
                Icons.monitor_weight,
                size: 16,
                color: Color(0xFF10B981),
              ),
              title: Text(
                r.data,
                style: const TextStyle(fontSize: 13, color: Color(0xFFE2E8F0)),
              ),
              subtitle: Text(
                r.binNumber != null ? 'Bin ${r.binNumber}' : r.ip,
                style: const TextStyle(fontSize: 10, color: Color(0xFF6B7280)),
              ),
              trailing: Text(
                r.date.substring(11, 19),
                style: const TextStyle(fontSize: 10, color: Color(0xFF6B7280)),
              ),
            ),
          )
          .toList(),
    );
  }
}
