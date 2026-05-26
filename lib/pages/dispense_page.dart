import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class DispensePage extends StatefulWidget {
  const DispensePage({super.key});
  @override
  State<DispensePage> createState() => _DispensePageState();
}

class _DispensePageState extends State<DispensePage> {
  final Map<int, TextEditingController> _weightCtrl = {};
  final Set<int> _selected = {};
  Map<int, bool> _processes = {};
  Timer? _poller;
  bool _busy = false;
  String _status = '';

  @override
  void initState() {
    super.initState();
    for (int i = 1; i <= 12; i++) _weightCtrl[i] = TextEditingController();
    _poll();
    _poller = Timer.periodic(const Duration(seconds: 5), (_) => _poll());
  }

  Future<void> _poll() async {
    try {
      final p = await ApiService.getBinProcesses();
      if (mounted) setState(() => _processes = p);
    } catch (_) {}
  }

  @override
  void dispose() {
    _poller?.cancel();
    for (final c in _weightCtrl.values) c.dispose();
    super.dispose();
  }

  Future<void> _drop(int bin) async {
    final w = double.tryParse(_weightCtrl[bin]!.text);
    if (w == null || w <= 0) {
      setState(() => _status = 'Invalid weight for Bin $bin');
      return;
    }
    setState(() => _busy = true);
    try {
      final ok = await ApiService.dispense(bin, w);
      if (mounted)
        setState(() => _status = ok ? 'Bin $bin: OK' : 'Bin $bin: Failed');
    } catch (e) {
      if (mounted) setState(() => _status = 'Error: $e');
    }
    setState(() => _busy = false);
  }

  Future<void> _batchDrop() async {
    if (_selected.isEmpty) return;
    setState(() => _busy = true);
    for (final bin in _selected) {
      await _drop(bin);
    }
    setState(() => _busy = false);
  }

  Future<void> _binControl(String action) async {
    setState(() => _status = '${action}ing bins...');
    try {
      final r = await ApiService.binControl(action);
      if (mounted) setState(() => _status = r['message'] ?? '${action} done');
    } catch (e) {
      if (mounted) setState(() => _status = 'Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dispensing')),
      body: LayoutBuilder(
        builder: (_, c) {
          final cols = c.maxWidth > 700 ? 4 : (c.maxWidth > 500 ? 3 : 2);
          return Column(
            children: [
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(6),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    childAspectRatio: 1.2,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                  ),
                  itemCount: 12,
                  itemBuilder: (_, i) => _binCard(i + 1),
                ),
              ),
              _batchPanel(),
            ],
          );
        },
      ),
    );
  }

  Widget _binCard(int bin) {
    final r = _processes[bin] ?? false;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF2D3748)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Bin $bin',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  color: Color(0xFF3B82F6),
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: r ? Colors.green.shade400 : Colors.red.shade400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Checkbox(
                value: _selected.contains(bin),
                onChanged: (v) {
                  setState(() {
                    v == true ? _selected.add(bin) : _selected.remove(bin);
                  });
                },
              ),
              Expanded(
                child: TextField(
                  controller: _weightCtrl[bin],
                  decoration: const InputDecoration(
                    isDense: true,
                    hintText: 'kg',
                    hintStyle: TextStyle(fontSize: 9, color: Color(0xFF6B7280)),
                    border: InputBorder.none,
                  ),
                  style: const TextStyle(fontSize: 11),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          SizedBox(
            width: double.infinity,
            height: 22,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                backgroundColor: Colors.blue.shade800,
              ),
              onPressed: _busy ? null : () => _drop(bin),
              child: const Text('DROP', style: TextStyle(fontSize: 9)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _batchPanel() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: const BoxDecoration(
        color: Color(0xFF161B22),
        border: Border(top: BorderSide(color: Color(0xFF2D3748))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _status,
            style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (_, c) {
              return Wrap(
                spacing: 4,
                runSpacing: 4,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _selected.isEmpty || _busy ? null : _batchDrop,
                    child: const Text(
                      'Batch DROP',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _busy ? null : () => _binControl('start'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade800,
                    ),
                    child: const Text('Start', style: TextStyle(fontSize: 11)),
                  ),
                  ElevatedButton(
                    onPressed: _busy ? null : () => _binControl('stop'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade800,
                    ),
                    child: const Text('Stop', style: TextStyle(fontSize: 11)),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
