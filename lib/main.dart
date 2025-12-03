import 'dart:async'; // ✅ Tambahan untuk timer
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart'; 
import 'next_screen.dart';   // Halaman Login
import 'beranda_page.dart';  // Halaman Utama/Dashboard

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Teknisi App',
      // ❌ JANGAN LANGSUNG KE PngBackgroundExample
      // home: PngBackgroundExample(),

      // ✅ GANTI KE WIDGET PENGECEK (AuthCheck)
      // Ini adalah gerbang pertama aplikasi
      home: AuthCheck(),
    );
  }
}

// ==========================================
// 1️⃣ WIDGET BARU: AUTH CHECK (GERBANG UTAMA)
// ==========================================
class AuthCheck extends StatefulWidget {
  const AuthCheck({super.key});

  @override
  State<AuthCheck> createState() => _AuthCheckState();
}

class _AuthCheckState extends State<AuthCheck> {
  @override
  void initState() {
    super.initState();
    _checkUserStatus();
  }

  Future<void> _checkUserStatus() async {
    // 1. Ambil Shared Preferences
    final prefs = await SharedPreferences.getInstance();

    // 2. Cek Token
    final String? token = prefs.getString('token');

    // Opsional: Beri jeda sedikit agar transisi tidak kasar
    // atau untuk menampilkan logo loading sebentar
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    if (token != null && token.isNotEmpty) {
      // ✅ KONDISI 1: SUDAH LOGIN (Token Ada)
      // Langsung masuk ke Beranda, user tidak perlu login lagi
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const BerandaPage()),
      );
    } else {
      // ❌ KONDISI 2: BELUM LOGIN (Token Kosong)
      // Tampilkan halaman awal (Background Ijo + Tombol Lanjutkan)
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const PngBackgroundExample()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // TAMPILAN SAAT LOADING (SPLASH SCREEN SEDERHANA)
    // Sesuaikan warna background dengan tema aplikasi agar mulus
    return Scaffold(
      backgroundColor: const Color(0xFFAFC7B6),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            // Ganti icon ini dengan Logo App Anda jika ada (Image.asset...)
            Icon(Icons.settings_suggest, size: 80, color: Colors.white),
            SizedBox(height: 20),
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 2️⃣ HALAMAN AWAL (KODE ASLI ANDA - TIDAK BERUBAH)
// ==========================================
class PngBackgroundExample extends StatelessWidget {
  const PngBackgroundExample({super.key});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final width = size.width;
    final height = size.height;
    final shortest = size.shortestSide;
    final textScale = mq.textScaler;

    final isPhoneSmall = shortest < 360 || height < 700;

    final bottomSafe = mq.padding.bottom;
    double dynamicBottomPadding =
        (isPhoneSmall ? 32.0 : 48.0) + (bottomSafe > 0 ? bottomSafe * 0.6 : 12.0);


    double buttonWidth = width * (isPhoneSmall ? 0.62 : 0.55);
    buttonWidth = (buttonWidth).clamp(180.0, 280.0);
    final double buttonHeight = isPhoneSmall ? 44.0 : 50.0;

    final double labelFont =
        (isPhoneSmall ? 13.0 : 14.0) * textScale.scale(1.0).clamp(1.0, 1.2);

    const imageAlignment = Alignment.topCenter;
    const imageFit = BoxFit.cover;

    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      removeBottom: true,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: const Color(0xFFAFC7B6),
        body: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Image.asset(
                'lib/img/bg.png',
                fit: imageFit,
                alignment: imageAlignment,
              ),
            ),

            SafeArea(
              minimum: EdgeInsets.only(bottom: dynamicBottomPadding),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  width: buttonWidth,
                  height: buttonHeight,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white, width: 2),
                      backgroundColor: const Color(0x66AFC7B6), // 40% opacity
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(40),
                      ),
                      visualDensity: isPhoneSmall
                          ? const VisualDensity(horizontal: -1, vertical: -1)
                          : VisualDensity.standard,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NextScreen()),
                      );
                    },
                    child: Text(
                      'LANJUTKAN',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: labelFont,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}