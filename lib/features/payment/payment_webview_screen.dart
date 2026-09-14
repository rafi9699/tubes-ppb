import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:streammatch/core/theme/app_theme.dart';
import 'package:streammatch/data/services/payment_service.dart';

class PaymentWebViewScreen extends StatefulWidget {
  final String snapToken;
  final String orderId;
  const PaymentWebViewScreen({super.key, required this.snapToken, required this.orderId});

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late WebViewController _controller;
  bool _loading = true;
  String _status = '';

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppTheme.bg)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) => setState(() => _loading = true),
        onPageFinished: (_) => setState(() => _loading = false),
        onNavigationRequest: (req) {
          final url = req.url;
          if (url.contains('finish') || url.contains('success')) {
            _onPaymentFinish(true);
            return NavigationDecision.prevent;
          }
          if (url.contains('error') || url.contains('failure')) {
            _onPaymentFinish(false);
            return NavigationDecision.prevent;
          }
          if (url.contains('unfinish') || url.contains('pending')) {
            _onPaymentPending();
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ))
      ..loadRequest(Uri.parse(
        'https://app.sandbox.midtrans.com/snap/v2/vtweb/${widget.snapToken}',
      ));
  }

  Future<void> _onPaymentFinish(bool success) async {
    setState(() { _loading = true; _status = 'Memverifikasi pembayaran...'; });

    final res = await PaymentService.verifyPayment(widget.orderId);
    if (!mounted) return;

    Navigator.pop(context, res['success'] == true);
  }

  void _onPaymentPending() {
    Navigator.pop(context, false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pembayaran pending. Selesaikan dalam 24 jam.'),
        backgroundColor: Color(0xFFBA7517),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran Premium'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context, false),
        ),
        actions: [
          if (!_loading)
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () => _controller.reload(),
            ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading)
            Container(
              color: AppTheme.bg,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(color: AppTheme.accent, strokeWidth: 2),
                    if (_status.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(_status, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
