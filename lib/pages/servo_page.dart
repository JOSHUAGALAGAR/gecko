import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ServoPage extends StatefulWidget {
  const ServoPage({super.key});
  @override
  State<ServoPage> createState() => _ServoPageState();
}

class _ServoPageState extends State<ServoPage> {
  Map<int, _ServoState> _states = {};
  bool _busy = false;
  final List<String> _log = [];

  @override
  void initState() {
    super.initState();
    for (int i = 1; i <= 12; i++) _states[i] = _ServoState();
  }

  Future<void> _checkStatus(int bin) async {
    setState(() => _states[bin]!.checking = true);
    try {
      final r = await ApiService.controlServo('status', bin);
      if (r.success && r.status != null) {
        setState(() {
          _states[bin]!.connected = true;
          _states[bin]!.diStatus = r.status!.diStatus ?? '0x0000';
          _states[bin]!.ccwl = r.status!.ccwl ?? 'UNKNOWN';
          _states[bin]!.cwl = r.status!.cwl ?? 'UNKNOWN';
          _states[bin]!.alarm = r.status!.alarmCode;
        });
        _log.insert(0, 'Bin $bin: OK');
      } else {
        setState(() => _states[bin]!.connected = false);
        _log.insert(0, 'Bin $bin: ${r.error ?? 'No response'}');
      }
    } catch (e) {
      _log.insert(0, 'Bin $bin error: $e');
    }
    setState(() => _states[bin]!.checking = false);
    if (_log.length > 50) _log.removeLast();
  }

  Future<void> _move(int bin, int pos) async {
    if (!_states[bin]!.connected) return;
    setState(() => _busy = true);
    try {
      final r = await ApiService.controlServo('move', bin, position: pos);
      _log.insert(0, 'Bin $bin → POS$pos: ${r.success ? "OK" : "Failed"}');
      if (r.status != null) {
        setState(() {
          _states[bin]!.diStatus = r.status!.diStatus ?? '0x0000';
          _states[bin]!.ccwl = r.status!.ccwl ?? 'UNKNOWN';
          _states[bin]!.cwl = r.status!.cwl ?? 'UNKNOWN';
        });
      }
    } catch (e) {
      _log.insert(0, 'Bin $bin move error: $e');
    }
    setState(() => _busy = false);
    if (_log.length > 50) _log.removeLast();
  }

  Future<void> _stop(int bin) async {
    try {
      final r = await ApiService.controlServo('stop', bin);
      _log.insert(0, 'Bin $bin STOP: ${r.success ? "OK" : "Failed"}');
    } catch (e) {
      _log.insert(0, 'Bin $bin stop error: $e');
    }
  }

  Future<void> _checkAll() async {
    setState(() => _busy = true);
    for (int i = 1; i <= 12; i++) {
      await _checkStatus(i);
      await Future.delayed(const Duration(milliseconds: 300));
    }
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Servo Control'),
        actions: [
          TextButton(
            onPressed: _busy ? null : _checkAll,
            child: const Text('Check All', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(6),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 0.8,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
              ),
              itemCount: 12,
              itemBuilder: (_, i) => _servoCard(i + 1),
            ),
          ),
          Container(
            height: 80,
            padding: const EdgeInsets.all(6),
            color: const Color(0xFF161B22),
            child: ListView(
              reverse: true,
              children: _log
                  .take(10)
                  .map(
                    (l) => Text(
                      l,
                      style: const TextStyle(
                        fontSize: 9,
                        color: Color(0xFF94A3B8),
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

  Widget _servoCard(int bin) {
    final s = _states[bin]!;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(
            color: s.connected ? Colors.green.shade400 : Colors.red.shade400,
            width: 3,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bin $bin',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3B82F6),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'DI: ${s.diStatus}',
            style: const TextStyle(fontSize: 8, color: Color(0xFF94A3B8)),
          ),
          if (s.alarm != null)
            Text(
              '⚠ ${s.alarm}',
              style: const TextStyle(fontSize: 8, color: Colors.red),
            ),
          const Spacer(),
          if (s.checking)
            const Center(
              child: SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else ...[
            SizedBox(
              height: 18,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: List.generate(
                  8,
                  (i) => Padding(
                    padding: const EdgeInsets.only(right: 2),
                    child: SizedBox(
                      width: 28,
                      height: 18,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: Colors.blue.shade900,
                        ),
                        onPressed: s.connected ? () => _move(bin, i + 1) : null,
                        child: Text(
                          'P${i + 1}',
                          style: const TextStyle(fontSize: 8),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 18,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor: Colors.red.shade800,
                      ),
                      onPressed: () => _stop(bin),
                      child: const Text('STOP', style: TextStyle(fontSize: 8)),
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                SizedBox(
                  width: 40,
                  height: 18,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => _checkStatus(bin),
                    child: const Text('?', style: TextStyle(fontSize: 10)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ServoState {
  bool connected = false;
  bool checking = false;
  String diStatus = '0x0000';
  String ccwl = 'UNKNOWN';
  String cwl = 'UNKNOWN';
  String? alarm;
}
