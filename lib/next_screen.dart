import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'beranda_page.dart';

// ✅ 1. TAMBAHKAN IMPORT UNTUK API SERVICE
import 'api/auth_service.dart'; // Ganti jika nama file Anda berbeda

class NextScreen extends StatefulWidget {
  const NextScreen({super.key});

  @override
  State<NextScreen> createState() => _NextScreenState();
}

class _NextScreenState extends State<NextScreen> {
  final TextEditingController _emailC = TextEditingController();
  final TextEditingController _passC = TextEditingController();
  bool _obscure = true;

  // ✅ 2. TAMBAHKAN STATE UNTUK LOADING & INSTANCE API SERVICE
  bool _isLoading = false;
  final ApiService _apiService = ApiService();

  @override
  void dispose() {
    _emailC.dispose();
    _passC.dispose();
    super.dispose();
  }

  // ✅ 3. BUAT FUNGSI UNTUK MENANGANI LOGIN
  Future<void> _handleLogin() async {
    // Validasi sederhana di sisi client
    if (_emailC.text.isEmpty || _passC.text.isEmpty) {
      _showError('Email dan password tidak boleh kosong.');
      return;
    }

    // Tampilkan loading
    setState(() => _isLoading = true);

    try {
      // Panggil API service
      final result = await _apiService.login(
        _emailC.text.trim(),
        _passC.text.trim(),
      );

      // Cek hasil
      if (result['success']) {
        // --- SUKSES ---
        // Hentikan loading (meskipun akan segera pindah halaman)
        if (mounted) setState(() => _isLoading = false);

        // Navigasi ke BerandaPage (sesuai kode Anda sebelumnya)
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => const BerandaPage(),
            ),
                (route) => false,
          );
        }
      } else {
        // --- GAGAL ---
        // Hentikan loading
        if (mounted) setState(() => _isLoading = false);
        // Tampilkan pesan error dari server
        _showError(result['message']);
      }
    } catch (e) {
      // --- ERROR JARINGAN / LAINNYA ---
      if (mounted) setState(() => _isLoading = false);
      _showError('Terjadi kesalahan. Periksa koneksi Anda.');
    }
  }

  // ✅ 4. BUAT FUNGSI HELPER UNTUK MENAMPILKAN ERROR (SnackBar)
  void _showError(String message) {
    if (!mounted) return; // Cek jika widget masih ada di tree
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ===========================
    // (SEMUA KODE UI ANDA YANG CANGGIH TETAP SAMA)
    // ... (media query, warna, border, dll tidak saya ubah) ...
    // ===========================
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final width = size.width;
    final height = size.height;
    final shortest = size.shortestSide;
    final textScale = mq.textScaler;
    final viewInsets = mq.viewInsets;
    final safe = mq.viewPadding;
    final isSmallPhone = shortest < 360 || height < 700;
    final double topGap = (height * 0.18).clamp(64.0, 180.0);
    final double dynamicBottom = (viewInsets.bottom > 0) ? (viewInsets.bottom + 12) : (safe.bottom + 12);
    final double maxFormWidth = 480;
    final double buttonHeight = isSmallPhone ? 44 : 50;
    final double fieldVPad = isSmallPhone ? 12 : 16;
    final double baseLabel = isSmallPhone ? 13 : 14;
    final double labelFont = baseLabel * textScale.scale(1.0).clamp(1.0, 1.2);
    const Color sage = Color(0xFF7D8C82);
    const Color cream = Color(0xFFF1F0E8);
    const Color borderColor = Color(0xFF7D8C82);
    OutlineInputBorder borderStyle() => OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: const BorderSide(color: borderColor, width: 1.5),
    );

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            Positioned.fill(
              child: SvgPicture.asset(
                'lib/svg/bg.svg',
                fit: BoxFit.cover,
              ),
            ),
            SafeArea(
              minimum: EdgeInsets.only(top: topGap, bottom: 16),
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 12,
                    bottom: dynamicBottom,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxFormWidth),
                    child: Container(
                      width: width,
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                      decoration: BoxDecoration(
                        color: cream,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 10,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // === Email ===
                          TextField(
                            controller: _emailC,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.username, AutofillHints.email],
                            decoration: InputDecoration(
                              hintText: 'Masukkan email',
                              hintStyle: const TextStyle(color: sage),
                              prefixIcon: const Icon(Icons.mail_outline, color: sage),
                              filled: true,
                              fillColor: cream,
                              contentPadding: EdgeInsets.symmetric(vertical: fieldVPad),
                              enabledBorder: borderStyle(),
                              focusedBorder: borderStyle(),
                            ),
                            style: TextStyle(fontSize: labelFont),
                          ),
                          const SizedBox(height: 14),

                          // === Password ===
                          TextField(
                            controller: _passC,
                            obscureText: _obscure,
                            autofillHints: const [AutofillHints.password],
                            decoration: InputDecoration(
                              hintText: 'Masukkan password',
                              hintStyle: const TextStyle(color: sage),
                              prefixIcon: const Icon(Icons.lock_outline, color: sage),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: sage,
                                ),
                                onPressed: () => setState(() => _obscure = !_obscure),
                              ),
                              filled: true,
                              fillColor: cream,
                              contentPadding: EdgeInsets.symmetric(vertical: fieldVPad),
                              enabledBorder: borderStyle(),
                              focusedBorder: borderStyle(),
                            ),
                            style: TextStyle(fontSize: labelFont),
                          ),
                          const SizedBox(height: 22),

                          // === Tombol LOGIN ===
                          SizedBox(
                            width: double.infinity,
                            height: buttonHeight,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: sage,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: 0,
                                visualDensity: isSmallPhone
                                    ? const VisualDensity(horizontal: -1, vertical: -1)
                                    : VisualDensity.standard,
                              ),

                              // ✅ 5. UPDATE ONPRESSED
                              // Panggil _handleLogin
                              // Nonaktifkan tombol saat _isLoading
                              onPressed: _isLoading ? null : _handleLogin,

                              // ✅ 6. UPDATE CHILD
                              // Tampilkan loading indicator jika _isLoading
                              child: _isLoading
                                  ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 3,
                                ),
                              )
                                  : Text(
                                'LOGIN',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 1.0,
                                  fontSize: labelFont,
                                ),
                              ),
                            ),
                          ),
                        ],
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