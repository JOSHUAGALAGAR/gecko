import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

class VFDStatus {
  final int id;
  final double frequency;
  final double voltage;
  final double current;
  final int rpm;
  final bool online;

  VFDStatus({
    required this.id,
    this.frequency = 0,
    this.voltage = 0,
    this.current = 0,
    this.rpm = 0,
    this.online = false,
  });

  static VFDStatus? parse(String dataString) {
    if (dataString.contains('OFFLINE')) {
      final match = RegExp(r'VFD:(\d+),OFFLINE').firstMatch(dataString);
      if (match != null) {
        return VFDStatus(id: int.parse(match.group(1)!));
      }
      return null;
    }
    final match = RegExp(
      r'VFD:(\d+),F:([\d.]+),V:([\d.]+),C:([\d.]+),RS:(\d+)',
    ).firstMatch(dataString);
    if (match != null) {
      return VFDStatus(
        id: int.parse(match.group(1)!),
        frequency: double.parse(match.group(2)!),
        voltage: double.parse(match.group(3)!),
        current: double.parse(match.group(4)!),
        rpm: int.parse(match.group(5)!),
        online: true,
      );
    }
    return null;
  }

  double get powerKW => voltage * current * 1.732 / 1000;
}

class WsWeightReading {
  final String date;
  final String ip;
  final String data;
  final int? binNumber;

  WsWeightReading({
    required this.date,
    required this.ip,
    required this.data,
    this.binNumber,
  });
}

class WsService {
  static const String _wsUrl = 'ws://10.108.0.8:8080';

  WebSocketChannel? _channel;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  static const int _maxReconnect = 20;

  final StreamController<WsWeightReading> _weightController =
      StreamController<WsWeightReading>.broadcast();
  final StreamController<Map<int, VFDStatus>> _vfdController =
      StreamController<Map<int, VFDStatus>>.broadcast();
  final StreamController<Map<String, dynamic>> _rawController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<WsWeightReading> get weightStream => _weightController.stream;
  Stream<Map<int, VFDStatus>> get vfdStream => _vfdController.stream;
  Stream<Map<String, dynamic>> get rawStream => _rawController.stream;

  bool _connected = false;
  bool get isConnected => _connected;
  bool get isDisconnected => !_connected;

  static const Map<String, int> binMapping = {
    '10.108.7.75': 1,
    '10.108.7.76': 2,
    '10.108.7.80': 3,
    '10.108.7.165': 4,
    '10.108.7.82': 5,
    '10.108.7.83': 6,
    '10.108.7.91': 7,
    '10.108.7.94': 8,
    '10.108.7.90': 9,
    '10.108.7.169': 10,
    '10.108.7.170': 11,
    '10.108.7.171': 12,
  };

  void connect() {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(_wsUrl));
      _connected = true;
      _reconnectAttempts = 0;

      _channel!.stream.listen(
        (data) {
          try {
            final msg = json.decode(data as String) as Map<String, dynamic>;
            final ip = msg['ip']?.toString() ?? '';
            _rawController.add(msg);

            // VFD data from IP 10.108.7.36
            if (ip == '10.108.7.36') {
              final dataStr = msg['data']?.toString() ?? '';
              if (dataStr.isNotEmpty) {
                final entries = dataStr.split(';');
                final vfds = <int, VFDStatus>{};
                for (final entry in entries) {
                  final parsed = VFDStatus.parse(entry);
                  if (parsed != null) {
                    vfds[parsed.id] = parsed;
                  }
                }
                if (vfds.isNotEmpty) {
                  _vfdController.add(vfds);
                }
              }
            }

            // Weight reading
            final binNumber = binMapping[ip];
            if (binNumber != null && msg['data'] != null) {
              final reading = WsWeightReading(
                date:
                    msg['date']?.toString() ?? DateTime.now().toIso8601String(),
                ip: ip,
                data: msg['data'].toString(),
                binNumber: binNumber,
              );
              _weightController.add(reading);
            }
          } catch (_) {}
        },
        onError: (error) {
          _connected = false;
          _scheduleReconnect();
        },
        onDone: () {
          _connected = false;
          _scheduleReconnect();
        },
      );
    } catch (_) {
      _connected = false;
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_reconnectAttempts >= _maxReconnect) return;
    _reconnectAttempts++;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(
      Duration(seconds: 3 * (_reconnectAttempts).clamp(1, 5)),
      connect,
    );
  }

  void disconnect() {
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _connected = false;
  }

  void dispose() {
    disconnect();
    _weightController.close();
    _vfdController.close();
    _rawController.close();
  }
}
