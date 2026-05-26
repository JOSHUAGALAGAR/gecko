import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.108.0.8';

  static Future<List<NetworkDevice>> getNetworkStatus() async {
    final r = await http
        .get(Uri.parse('$baseUrl/api/network-status'))
        .timeout(const Duration(seconds: 5));
    final d = json.decode(r.body);
    if (d['success'] == true)
      return (d['devices'] as List)
          .map((e) => NetworkDevice.fromJson(e))
          .toList();
    throw Exception(d['error'] ?? 'Failed');
  }

  static Future<Map<int, bool>> getBinProcesses() async {
    final r = await http
        .get(Uri.parse('$baseUrl/api/bin_processes'))
        .timeout(const Duration(seconds: 5));
    final d = json.decode(r.body) as Map<String, dynamic>;
    return d.map((k, v) => MapEntry(int.parse(k), v as bool));
  }

  static Future<List<Product>> getProducts() async {
    final r = await http
        .get(Uri.parse('$baseUrl/api/products-list'))
        .timeout(const Duration(seconds: 5));
    final d = json.decode(r.body);
    if (d['success'] == true)
      return (d['products'] as List).map((e) => Product.fromJson(e)).toList();
    return [];
  }

  static Future<List<BinQuantity>> getProductQuantities(int pid) async {
    final r = await http
        .get(Uri.parse('$baseUrl/api/product-quantities-detailed/$pid'))
        .timeout(const Duration(seconds: 5));
    final d = json.decode(r.body);
    if (d['success'] == true)
      return (d['data'] as List).map((e) => BinQuantity.fromJson(e)).toList();
    return [];
  }

  static Future<Map<int, ShutterBin>> getShutterInfo() async {
    final r = await http
        .get(Uri.parse('$baseUrl/api/get_all_shutter_info'))
        .timeout(const Duration(seconds: 5));
    final d = json.decode(r.body);
    if (d['success'] == true) {
      return (d['shutters'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(int.parse(k), ShutterBin.fromJson(v)),
      );
    }
    return {};
  }

  static Future<bool> controlShutter(
    String ip,
    int pin,
    String state,
    int bin,
    String type,
  ) async {
    final r = await http
        .post(
          Uri.parse('$baseUrl/api/control_shutter'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'ip': ip,
            'pin': pin,
            'state': state,
            'bin': bin,
            'type': type,
            'action': state == '1' ? 'open' : 'close',
          }),
        )
        .timeout(const Duration(seconds: 5));
    return (json.decode(r.body))['success'] == true;
  }

  static Future<ServoResponse> controlServo(
    String command,
    int bin, {
    int? position,
  }) async {
    final body = <String, dynamic>{'command': command, 'bin': bin};
    if (position != null) body['position'] = position;
    final r = await http
        .post(
          Uri.parse('$baseUrl/api/servo'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode(body),
        )
        .timeout(const Duration(seconds: 5));
    return ServoResponse.fromJson(json.decode(r.body));
  }

  static Future<bool> dispense(int bin, double weight) async {
    final r = await http
        .post(
          Uri.parse('$baseUrl/api/dispense'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'bin': bin, 'weight': weight}),
        )
        .timeout(const Duration(seconds: 10));
    return (json.decode(r.body))['success'] == true;
  }

  static Future<Map<String, dynamic>> binControl(String action) async {
    final r = await http
        .post(Uri.parse('$baseUrl/api/bin_control/$action'))
        .timeout(const Duration(seconds: 10));
    return json.decode(r.body);
  }

  static Future<List<BinLog>> getBinLogsAll() async {
    final r = await http
        .get(Uri.parse('$baseUrl/api/bin_logs_all'))
        .timeout(const Duration(seconds: 5));
    return (json.decode(r.body) as List)
        .map((e) => BinLog.fromJson(e))
        .toList();
  }
}

class NetworkDevice {
  final String category;
  final String? subcategory;
  final int? bin;
  final String? deviceType;
  final String ipAddress;
  final String status;
  final String? ping;
  NetworkDevice({
    required this.category,
    this.subcategory,
    this.bin,
    this.deviceType,
    required this.ipAddress,
    required this.status,
    this.ping,
  });
  factory NetworkDevice.fromJson(Map<String, dynamic> j) => NetworkDevice(
    category: j['category'] ?? '',
    subcategory: j['subcategory']?.toString(),
    bin: j['bin'] is int ? j['bin'] as int? : int.tryParse('${j['bin']}'),
    deviceType: j['device_type']?.toString(),
    ipAddress: j['ip_address'] ?? '',
    status: j['status'] ?? 'offline',
    ping: j['ping']?.toString(),
  );
  bool get isOnline => status == 'online';
}

class Product {
  final int id;
  final String name;
  Product({required this.id, required this.name});
  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: j['product_id'] ?? 0,
    name: (j['product_name'] ?? '').toString(),
  );
}

class BinQuantity {
  final int binNo;
  final String item;
  final double quantity;
  BinQuantity({
    required this.binNo,
    required this.item,
    required this.quantity,
  });
  factory BinQuantity.fromJson(Map<String, dynamic> j) => BinQuantity(
    binNo: j['bin_no'] ?? 0,
    item: (j['item'] ?? '').toString(),
    quantity: (j['quantity'] ?? 0).toDouble(),
  );
}

class ShutterInfo {
  final String ip;
  final int pin;
  String status;
  ShutterInfo({required this.ip, required this.pin, this.status = 'UNKNOWN'});
  factory ShutterInfo.fromJson(Map<String, dynamic> j) => ShutterInfo(
    ip: j['ip'] ?? '',
    pin: j['pin'] ?? 0,
    status: j['status'] ?? 'UNKNOWN',
  );
}

class ShutterBin {
  final ShutterInfo? refill;
  final ShutterInfo? upper;
  final ShutterInfo? lower;
  ShutterBin({this.refill, this.upper, this.lower});
  factory ShutterBin.fromJson(Map<String, dynamic> j) => ShutterBin(
    refill: j['refill'] != null ? ShutterInfo.fromJson(j['refill']) : null,
    upper: j['upper'] != null ? ShutterInfo.fromJson(j['upper']) : null,
    lower: j['lower'] != null ? ShutterInfo.fromJson(j['lower']) : null,
  );
}

class ServoResponse {
  final bool success;
  final String? error;
  final ServoStatus? status;
  ServoResponse({required this.success, this.error, this.status});
  factory ServoResponse.fromJson(Map<String, dynamic> j) => ServoResponse(
    success: j['success'] == true,
    error: j['error']?.toString(),
    status: j['status'] != null ? ServoStatus.fromJson(j['status']) : null,
  );
}

class ServoStatus {
  final String? ccwl;
  final String? cwl;
  final String? diStatus;
  final String? alarmCode;
  ServoStatus({this.ccwl, this.cwl, this.diStatus, this.alarmCode});
  factory ServoStatus.fromJson(Map<String, dynamic> j) => ServoStatus(
    ccwl: j['ccwl']?.toString(),
    cwl: j['cwl']?.toString(),
    diStatus: j['diStatus']?.toString(),
    alarmCode: j['alarmCode']?.toString(),
  );
}

class BinLog {
  final int logNumber;
  final String content;
  final bool error;
  BinLog({required this.logNumber, required this.content, required this.error});
  factory BinLog.fromJson(Map<String, dynamic> j) => BinLog(
    logNumber: j['logNumber'] ?? 0,
    content: j['content'] ?? '',
    error: j['error'] == true,
  );
}
