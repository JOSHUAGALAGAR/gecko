import 'package:flutter/material.dart';
import 'services/websocket_service.dart';
import 'pages/dashboard_page.dart';
import 'pages/network_page.dart';
import 'pages/weight_page.dart';
import 'pages/vfd_page.dart';
import 'pages/dispense_page.dart';
import 'pages/servo_page.dart';
import 'pages/shutter_page.dart';
import 'pages/production_page.dart';
import 'pages/bin_logs_page.dart';
import 'pages/logs_monitor_page.dart';
import 'pages/cad_page.dart';
import 'pages/demo_page.dart';

void main() {
  runApp(const FeedsApp());
}

class FeedsApp extends StatefulWidget {
  const FeedsApp({super.key});
  @override
  State<FeedsApp> createState() => _FeedsAppState();
}

class _FeedsAppState extends State<FeedsApp> {
  final WsService _wsService = WsService();

  @override
  void initState() {
    super.initState();
    _wsService.connect();
  }

  @override
  void dispose() {
    _wsService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Feeds Live',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: Colors.blue.shade400,
          secondary: Colors.teal.shade400,
          surface: const Color(0xFF0D1117),
        ),
        scaffoldBackgroundColor: const Color(0xFF0A0E17),
        drawerTheme: const DrawerThemeData(backgroundColor: Color(0xFF161B22)),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF161B22),
          foregroundColor: Color(0xFFE2E8F0),
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF161B22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        useMaterial3: true,
      ),
      home: MainPage(wsService: _wsService),
    );
  }
}

class NavItem {
  final String id;
  final String label;
  final IconData icon;
  final Widget Function(BuildContext) builder;
  const NavItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.builder,
  });
}

class NavCategory {
  final String name;
  final IconData icon;
  final List<NavItem> items;
  const NavCategory({
    required this.name,
    required this.icon,
    required this.items,
  });
}

class MainPage extends StatefulWidget {
  final WsService wsService;
  const MainPage({super.key, required this.wsService});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  String _current = 'home';
  bool _connected = false;

  late final List<NavCategory> _categories;

  @override
  void initState() {
    super.initState();
    widget.wsService.connect();
    widget.wsService.vfdStream.listen((_) {
      if (mounted && !_connected) setState(() => _connected = true);
    });
    widget.wsService.weightStream.listen((_) {
      if (mounted && !_connected) setState(() => _connected = true);
    });

    _categories = [
      NavCategory(
        name: 'MONITORING',
        icon: Icons.visibility_outlined,
        items: [
          NavItem(
            id: 'home',
            label: 'Dashboard',
            icon: Icons.dashboard_outlined,
            builder: (_) => DashboardPage(wsService: widget.wsService),
          ),
          NavItem(
            id: 'network',
            label: 'Network Status',
            icon: Icons.lan_outlined,
            builder: (_) => const NetworkPage(),
          ),
          NavItem(
            id: 'weight',
            label: 'Weight Monitor',
            icon: Icons.monitor_weight_outlined,
            builder: (_) => WeightPage(wsService: widget.wsService),
          ),
          NavItem(
            id: 'vfd',
            label: 'VFD Monitor',
            icon: Icons.speed_outlined,
            builder: (_) => VfdPage(wsService: widget.wsService),
          ),
        ],
      ),
      NavCategory(
        name: 'CONTROLS',
        icon: Icons.tune_outlined,
        items: [
          NavItem(
            id: 'dispense',
            label: 'Dispensing',
            icon: Icons.playlist_remove_outlined,
            builder: (_) => const DispensePage(),
          ),
          NavItem(
            id: 'servo',
            label: 'Servo Control',
            icon: Icons.radar_outlined,
            builder: (_) => const ServoPage(),
          ),
          NavItem(
            id: 'shutter',
            label: 'Shutter Control',
            icon: Icons.view_sidebar_outlined,
            builder: (_) => const ShutterPage(),
          ),
          NavItem(
            id: 'production',
            label: 'Production',
            icon: Icons.inventory_2_outlined,
            builder: (_) => const ProductionPage(),
          ),
        ],
      ),
      NavCategory(
        name: 'LOGGING',
        icon: Icons.history_outlined,
        items: [
          NavItem(
            id: 'bin_logs',
            label: 'Bin Logs',
            icon: Icons.list_alt_outlined,
            builder: (_) => const BinLogsPage(),
          ),
          NavItem(
            id: 'logs',
            label: 'System Logs',
            icon: Icons.bar_chart_outlined,
            builder: (_) => const LogsMonitorPage(),
          ),
        ],
      ),
      NavCategory(
        name: 'VISUALIZATION',
        icon: Icons.auto_awesome_outlined,
        items: [
          NavItem(
            id: 'cad',
            label: '3D Viewer',
            icon: Icons.view_in_ar_outlined,
            builder: (_) => const CadPage(),
          ),
          NavItem(
            id: 'demo',
            label: 'Demo',
            icon: Icons.note_outlined,
            builder: (_) => const DemoPage(),
          ),
        ],
      ),
    ];
  }

  NavItem _find(String id) {
    for (final c in _categories) {
      for (final i in c.items) {
        if (i.id == id) return i;
      }
    }
    return _categories.first.items.first;
  }

  @override
  Widget build(BuildContext context) {
    final current = _find(_current);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            const SizedBox(width: 4),
            Icon(current.icon, size: 18, color: Colors.blue.shade300),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                current.label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _connected
                    ? Colors.green.withValues(alpha: 0.15)
                    : Colors.red.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: (_connected ? Colors.green : Colors.red).withValues(
                    alpha: 0.3,
                  ),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _connected
                          ? Colors.green.shade400
                          : Colors.red.shade400,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _connected ? 'LIVE' : 'OFF',
                    style: TextStyle(
                      fontSize: 9,
                      color: _connected
                          ? Colors.green.shade200
                          : Colors.red.shade200,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: current.builder(context),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color(0xFF2D3748), width: 1),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade800.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.widgets_outlined,
                      color: Color(0xFF60A5FA),
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Temporary Bins',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFE2E8F0),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'System Control Panel',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: _categories
                    .map((cat) => _buildCategory(cat))
                    .toList(),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Color(0xFF2D3748), width: 1),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _connected
                          ? Colors.green.shade400
                          : Colors.red.shade400,
                      boxShadow: [
                        BoxShadow(
                          color: (_connected ? Colors.green : Colors.red)
                              .shade400
                              .withValues(alpha: 0.4),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _connected ? 'System Online' : 'Disconnected',
                    style: TextStyle(
                      fontSize: 12,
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
      ),
    );
  }

  Widget _buildCategory(NavCategory cat) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(
            children: [
              Icon(cat.icon, size: 14, color: const Color(0xFF6B7280)),
              const SizedBox(width: 8),
              Text(
                cat.name,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B7280),
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
        ...cat.items.map((item) => _buildItem(item)),
      ],
    );
  }

  Widget _buildItem(NavItem item) {
    final active = _current == item.id;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            setState(() => _current = item.id);
            Navigator.of(context).pop();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: active
                  ? Colors.blue.withValues(alpha: 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: active
                  ? Border.all(color: Colors.blue.withValues(alpha: 0.2))
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  size: 18,
                  color: active
                      ? Colors.blue.shade300
                      : const Color(0xFF9CA3AF),
                ),
                const SizedBox(width: 12),
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    color: active
                        ? Colors.blue.shade200
                        : const Color(0xFFD1D5DB),
                  ),
                ),
                const Spacer(),
                if (active)
                  Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF60A5FA),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
