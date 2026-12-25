import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

/// Prototipi (`assets/uygulama`) tam ekran açar. Ekranlar Flutter'a yazılana
/// kadar uygulamanın güncel hâli budur. Dosyayı `apk/hazirla.py` üretir.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    const MaterialApp(
      title: 'Kuru',
      debugShowCheckedModeBanner: false,
      home: PrototypePage(),
    ),
  );
}

class PrototypePage extends StatefulWidget {
  const PrototypePage({super.key});

  @override
  State<PrototypePage> createState() => _PrototypePageState();
}

class _PrototypePageState extends State<PrototypePage> {
  final _web = WebViewController();
  bool _night = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    await _web.setJavaScriptMode(JavaScriptMode.unrestricted);
    await _web.setBackgroundColor(const Color(0xFFFFF5D1));
    // Gece havasında durum çubuğu yazıları beyaz olur.
    await _web.addJavaScriptChannel(
      'KabukKanal',
      onMessageReceived: (m) {
        if (mounted) setState(() => _night = m.message == '1');
      },
    );
    final platform = _web.platform;
    if (platform is AndroidWebViewController) {
      // Sayfa 352 birim genişliğe göre çizilidir, telefona ölçeklenir.
      await platform.setUseWideViewPort(true);
      await platform.setTextZoom(100);
    }
    await _web.loadFlutterAsset('assets/uygulama/index.html');
  }

  /// Önce açık pencere kapanır, sonra ana ekrana dönülür, en son çıkılır.
  Future<void> _back() async {
    Object handled = false;
    try {
      handled = await _web.runJavaScriptReturningResult('geri()');
    } on Exception {
      // Sayfa henüz yüklenmedi: doğrudan çık.
    }
    if (handled.toString() != 'true') await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _back();
    },
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: (_night ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(top: false, child: WebViewWidget(controller: _web)),
      ),
    ),
  );
}
