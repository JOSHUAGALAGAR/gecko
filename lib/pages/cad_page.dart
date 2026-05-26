import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class CadPage extends StatefulWidget {
  const CadPage({super.key});
  @override
  State<CadPage> createState() => _CadPageState();
}

class _CadPageState extends State<CadPage> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
        '(KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            setState(() => _loading = false);
            _inject();
          },
        ),
      )
      ..loadRequest(Uri.parse('http://10.108.0.8/api/content/cad'));
  }

  Future<void> _inject() async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      await _controller.runJavaScript('''
        (function() {
          var h = document.querySelector('.compact-header');
          if (h) h.style.display = 'none';
          var s = document.querySelector('.sidebar-container');
          if (s) s.style.display = 'none';
          var m = document.querySelector('.main-layout');
          if (m) m.style.margin = '0';
          var c = document.getElementById('content-container');
          if (c) { c.style.padding = '0'; c.style.margin = '0'; }
        })();
      ''');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('3D Viewer')),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
