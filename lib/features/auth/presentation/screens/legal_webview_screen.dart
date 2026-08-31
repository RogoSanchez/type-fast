import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Muestra una página legal (Términos y Condiciones, Política de Privacidad
/// — ambas alojadas en Firebase Hosting, ver [LegalLinks]) en un navegador
/// embebido, sin salir de la app. Genérica para no duplicar el mismo
/// `WebViewController`/AppBar por cada página legal.
class LegalWebViewScreen extends StatefulWidget {
  const LegalWebViewScreen({super.key, required this.url, required this.title});

  final String url;
  final String title;

  @override
  State<LegalWebViewScreen> createState() => _LegalWebViewScreenState();
}

class _LegalWebViewScreenState extends State<LegalWebViewScreen> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.disabled)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _loading = true),
          onPageFinished: (_) => setState(() => _loading = false),
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
