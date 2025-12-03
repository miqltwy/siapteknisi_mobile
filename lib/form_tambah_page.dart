import 'package:flutter/material.dart';
import 'api/pesanan_service.dart';
import 'package:untitled1/models/model_kategori.dart';

class Halamantambah extends StatefulWidget {
  const Halamantambah({super.key});

  @override
  State<Halamantambah> createState() => _HalamantambahState();
}

class _HalamantambahState extends State<Halamantambah> {
  // ✅ 3. TAMBAHKAN STATE MANAGEMENT
  final _formKey = GlobalKey<FormState>();
  final PesananService _apiService = PesananService();
  final TextEditingController _deskripsiController = TextEditingController();

  // State untuk memuat kategori
  late Future<List<Kategori>> _futureKategori;
  // State untuk menyimpan pilihan
  int? _selectedKategoriId;
  // State untuk loading tombol kirim
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Panggil API kategori saat halaman dibuka
    _futureKategori = _apiService.getKategoriList();
  }

  @override
  void dispose() {
    _deskripsiController.dispose();
    super.dispose();
  }

  // ✅ 4. FUNGSI UNTUK SUBMIT FORM
  Future<void> _submitPesanan() async {
    // Validasi form dulu
    if (!_formKey.currentState!.validate()) {
      return; // Jika validasi gagal, jangan lakukan apa-apa
    }

    // Jika tervalidasi, set loading
    setState(() => _isSubmitting = true);

    try {
      // Panggil API
      final result = await _apiService.buatPesananBaru(
        kategoriId: _selectedKategoriId!, // Kita tahu ini tidak null karena validasi
        deskripsi: _deskripsiController.text,
      );

      // Jika berhasil
      if (mounted) {
        _showSnackBar(result['message'], isError: false);
        // Kembali ke halaman sebelumnya
        Navigator.pop(context);
      }
    } catch (e) {
      // Jika error
      if (mounted) {
        _showSnackBar(e.toString(), isError: true);
      }
    } finally {
      // Selalu hentikan loading
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  // ✅ 5. HELPER UNTUK SNACKBAR
  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ===== (Semua variabel media query Anda tetap sama) =====
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final height = size.height;
    final textScale = mq.textScaler.scale(1.0).clamp(1.0, 1.2);
    final viewInsets = mq.viewInsets;
    final safe = mq.viewPadding;
    final double topGap = (height * 0.04).clamp(24.0, 24.0);
    final double bottomPad = (viewInsets.bottom > 0 ? viewInsets.bottom : safe.bottom) + 16;
    const bgGreen = Color(0xFFA7C1A8);
    const backBtnGreen = Color(0xFF819A91);
    final double titleFont = 22.0 * textScale;
    const double maxFormWidth = 520;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: bgGreen,
        body: SafeArea(
          minimum: EdgeInsets.only(top: topGap),
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              // ✅ 6. UPDATE PADDING BAWAH DINAMIS
              padding:
              EdgeInsets.fromLTRB(20, 12, 20, bottomPad), // Ganti 233
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: maxFormWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: backBtnGreen,
                        foregroundColor: Colors.white ,

                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        "Kembali",
                        style: TextStyle(fontSize: 14 * textScale),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Buat Pesanan Baru",
                      style: TextStyle(
                        fontSize: titleFont,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ✅ 7. GUNAKAN FutureBuilder UNTUK MEMUAT FORM
                    FutureBuilder<List<Kategori>>(
                      future: _futureKategori,
                      builder: (context, snapshot) {
                        // === Saat Loading ===
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32.0),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        // === Saat Error ===
                        if (snapshot.hasError) {
                          return Center(
                            child: Text('Gagal memuat kategori: ${snapshot.error}'),
                          );
                        }

                        // === Saat Sukses ===
                        final kategoriList = snapshot.data;
                        if (kategoriList == null || kategoriList.isEmpty) {
                          return const Center(
                            child: Text('Tidak ada data kategori ditemukan.'),
                          );
                        }

                        // Tampilkan Form jika data sukses dimuat
                        return _buildForm(context, kategoriList);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ✅ 8. PINDAHKAN FORM KE WIDGET TERPISAH
  Widget _buildForm(BuildContext context, List<Kategori> kategoriList) {
    final mq = MediaQuery.of(context);
    final textScale = mq.textScaler.scale(1.0).clamp(1.0, 1.2);
    final isSmallPhone = mq.size.shortestSide < 360 || mq.size.height < 700;
    const cardCream = Color(0xFFEDEDE0);
    const cardBorder = Color(0xFFBFC6B6);
    const fieldBorder = Color(0xFFC7D0C1);
    const buttonGreen = Color(0xFF24A31A);
    final double labelFont = 12.0 * textScale;
    final double fieldVPad = isSmallPhone ? 10 : 12;
    final double descRadius = isSmallPhone ? 8 : 10;
    const double maxFormWidth = 520;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardCream,
        border: Border.all(color: cardBorder),
        boxShadow: const [
          BoxShadow(color: Colors.black12, offset: Offset(0, 1), blurRadius: 2),
        ],
      ),
      // ✅ 9. BUNGKUS DENGAN Form
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Informasi Pesanan",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16 * textScale,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),

            // ===== Kategori masalah (Dropdown)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Kategori masalah",
                style: TextStyle(fontSize: labelFont, color: Colors.black),
              ),
            ),
            const SizedBox(height: 6),
            // ✅ 10. GANTI TextField MENJADI DropdownButtonFormField
            DropdownButtonFormField<int>(
              // Hapus parameter 'value'
              hint: const Text('Pilih Kategori'),
              isExpanded: true,
              items: kategoriList.map((Kategori kategori) {
                return DropdownMenuItem<int>(
                  value: kategori.id,
                  child: Text(kategori.nama),
                );
              }).toList(),
              onChanged: (int? newValue) {
                setState(() {
                  _selectedKategoriId = newValue;
                });
              },
              // Gunakan selectedItemBuilder untuk menampilkan item terpilih
              selectedItemBuilder: (BuildContext context) {
                return kategoriList.map((Kategori kategori) {
                  return Text(kategori.nama);
                }).toList();
              },
              // Validasi
              validator: (value) =>
              value == null ? 'Silakan pilih kategori' : null,
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: cardCream,
                contentPadding:
                EdgeInsets.symmetric(horizontal: 14, vertical: fieldVPad),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: fieldBorder, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: fieldBorder, width: 1.2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: Colors.red, width: 1),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: Colors.red, width: 1.2),
                ),
              ),
              style: TextStyle(fontSize: 14 * textScale, color: Colors.black),
            ),

            const SizedBox(height: 18),

            // ===== Deskripsi
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Deskripsi",
                style: TextStyle(fontSize: labelFont, color: Colors.black),
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              // ✅ 11. TAMBAHKAN CONTROLLER DAN VALIDATOR
              controller: _deskripsiController,
              maxLines: 4,
              decoration: InputDecoration(
                filled: true,
                fillColor: cardCream,
                contentPadding: const EdgeInsets.all(12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(descRadius),
                  borderSide: const BorderSide(color: fieldBorder, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(descRadius),
                  borderSide: const BorderSide(color: fieldBorder, width: 1.2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(descRadius),
                  borderSide: const BorderSide(color: Colors.red, width: 1),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(descRadius),
                  borderSide: const BorderSide(color: Colors.red, width: 1.2),
                ),
              ),
              style: TextStyle(fontSize: 14 * textScale),
              textInputAction: TextInputAction.done,
              // Validasi
              validator: (value) =>
              (value == null || value.isEmpty)
                  ? 'Deskripsi tidak boleh kosong'
                  : null,
            ),

            const SizedBox(height: 22),

            // Tombol SELESAI
            SizedBox(
              width: (mq.size.width * 0.7).clamp(220.0, maxFormWidth * 0.7),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttonGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(
                    vertical: isSmallPhone ? 10 : 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  visualDensity: isSmallPhone
                      ? const VisualDensity(horizontal: -1, vertical: -1)
                      : VisualDensity.standard,
                ),
                // ✅ 12. UPDATE ONPRESSED
                // Nonaktifkan tombol saat loading
                onPressed: _isSubmitting ? null : _submitPesanan,
                child: _isSubmitting
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : Text(
                  "SELESAI",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    fontSize: 14 * textScale,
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