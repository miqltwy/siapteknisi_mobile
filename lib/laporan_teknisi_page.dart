import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'next_screen.dart';
import 'widgets/shared_widgets.dart';
import 'beranda_page.dart';

import 'api/pesanan_service.dart';
import 'package:untitled1/models/model_laporan.dart';

class LaporanTeknisiPage extends StatefulWidget {
  final int pesananId;

  const LaporanTeknisiPage({
    super.key,
    required this.pesananId,
  });

  @override
  State<LaporanTeknisiPage> createState() => _LaporanTeknisiPageState();
}

class _LaporanTeknisiPageState extends State<LaporanTeknisiPage> {
  final int _selectedIndex = 1;
  final PesananService _apiService = PesananService();
  late Future<Laporan> _futureLaporan;

  @override
  void initState() {
    super.initState();
    Intl.defaultLocale = 'id_ID';
    _futureLaporan = _apiService.getLaporan(widget.pesananId);
  }

  void _cobaLagi() {
    setState(() {
      _futureLaporan = _apiService.getLaporan(widget.pesananId);
    });
  }

  String _formatTanggal(DateTime dateTime) {
    try {
      return DateFormat('dd MMMM yyyy', 'id_ID').format(dateTime).toUpperCase();
    } catch (e) {
      return 'N/A';
    }
  }

  void _onItemTapped(int index) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => BerandaPage(initialIndex: index),
      ),
          (route) => false,
    );

    if (index == 3) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Logout'),
          content: const Text('Yakin ingin keluar?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear(); // atau prefs.remove('token');

                // 2. Kembali ke halaman awal (MyApp / AuthCheck)
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const NextScreen()),
                      (route) => false,
                );
              },
              child: const Text('Ya'),
            ),
          ],
        ),
      );
      return;
    }
  }

  void _showImagePreview(BuildContext context, ImageProvider image) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        child: InteractiveViewer(
          child: Image(image: image),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final textScale = mq.textScaler.scale(1.0).clamp(1.0, 1.2);

    // ✅ 1. Samakan Variabel Padding dengan Detail Pesanan
    final bottomSafe = mq.viewPadding.bottom;
    const double navHeight = kBottomNavigationBarHeight;
    final double bottomContentPad = 24 + navHeight + (bottomSafe > 0 ? bottomSafe * 0.6 : 12);
    final double topSafeMin = (size.height * 0.06).clamp(32.0, 64.0);
    final double titleFont = 18.0 * textScale;

    return Scaffold(
      backgroundColor: const Color(0xFFA7C1A8),

      body: SafeArea(
        minimum: EdgeInsets.only(top: topSafeMin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // === BAGIAN HEADER (Statis tapi Padding Disamakan) ===
            Padding(
              // ✅ 2. Gunakan padding Top: 12 agar sama dengan 'DetailPesananPage'
              padding: const EdgeInsets.only(left: 16, right: 16, top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HeaderBack(title: 'Laporan Teknisi', fontSize: titleFont),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      BreadcrumbText(
                        text: 'Pesanan',
                        onTap: () {
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        },
                      ),
                      const Text('  >  ', style: TextStyle(fontSize: 12, color: Colors.black)),
                      BreadcrumbText(
                        text: 'Detail',
                        onTap: () {
                          Navigator.of(context).pop();
                        },
                      ),
                      const Text('  >  ', style: TextStyle(fontSize: 12, color: Colors.black)),
                      const BreadcrumbText(text: 'Laporan'),
                    ],
                  ),
                ],
              ),
            ),

            // Jarak antara breadcrumb dan konten (Sama seperti detail: 16)
            const SizedBox(height: 16),

            // === BAGIAN KONTEN DINAMIS ===
            Expanded(
              child: FutureBuilder<Laporan>(
                future: _futureLaporan,
                builder: (context, snapshot) {
                  // 1. LOADING
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // 2. ERROR
                  if (snapshot.hasError) {
                    bool belumAda = snapshot.error.toString().contains('belum tersedia');
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                                belumAda ? Icons.assignment_late_outlined : Icons.error_outline,
                                size: 60,
                                color: Colors.black26
                            ),
                            const SizedBox(height: 16),
                            Text(
                              belumAda
                                  ? 'Teknisi belum membuat laporan untuk pesanan ini.'
                                  : 'Gagal memuat laporan:\n${snapshot.error}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: belumAda ? Colors.black26 : Colors.redAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (!belumAda)
                              ElevatedButton(
                                onPressed: _cobaLagi,
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                                child: const Text('Coba Lagi', style: TextStyle(color: Colors.black)),
                              )
                          ],
                        ),
                      ),
                    );
                  }

                  // 3. SUKSES
                  final laporan = snapshot.data!;
                  List<String> images = laporan.fotoUrls;

                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    // ✅ 3. Padding bawah disamakan variabelnya
                    padding: EdgeInsets.fromLTRB(16, 0, 16, bottomContentPad),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF93AC9B),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RowLabelValue(
                              label: 'NO. TIKET',
                              value: laporan.noTiket,
                              width: 140),
                          const SizedBox(height: 6),
                          RowLabelValue(
                              label: 'TANGGAL',
                              value: _formatTanggal(laporan.tanggal),
                              width: 140),
                          const SizedBox(height: 6),
                          RowLabelValue(
                              label: 'TEKNISI',
                              value: laporan.namaTeknisi.toUpperCase(),
                              width: 140),
                          const SizedBox(height: 10),
                          const LabelBox(text: 'FOTO BUKTI', width: 140),
                          const SizedBox(height: 8),

                          if (images.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2), // Fix .withValues jika flutter versi lama
                                  borderRadius: BorderRadius.circular(4)
                              ),
                              child: const Text(
                                'Tidak ada foto bukti yang dilampirkan.',
                                style: TextStyle(color: Colors.white, fontStyle: FontStyle.italic),
                                textAlign: TextAlign.center,
                              ),
                            )
                          else
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: List.generate(images.length, (i) {
                                return GestureDetector(
                                  onTap: () => _showImagePreview(context, NetworkImage(images[i])),
                                  child: Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.white),
                                      borderRadius: BorderRadius.circular(4),
                                      color: Colors.grey[300],
                                      image: DecorationImage(
                                        image: NetworkImage(images[i]),
                                        fit: BoxFit.cover,
                                        onError: (exception, stackTrace) {
                                          debugPrint('Gagal load gambar: $exception');
                                        },
                                      ),
                                    ),
                                    child: Image.network(
                                      images[i],
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return const Icon(Icons.broken_image, color: Colors.grey);
                                      },
                                    ),
                                  ),
                                );
                              }),
                            ),

                          const SizedBox(height: 12),
                          RowLabelValue(
                            label: 'CATATAN',
                            value: laporan.catatan,
                            width: 140,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}