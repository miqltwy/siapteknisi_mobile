import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled1/api/pesanan_service.dart';
import 'package:untitled1/models/model_pesanan.dart';
import 'next_screen.dart';
import 'laporan_teknisi_page.dart';
import 'widgets/shared_widgets.dart';
import 'beranda_page.dart';

class DetailPesananPage extends StatefulWidget {
  final int pesananId;

  const DetailPesananPage({
    super.key,
    required this.pesananId,
  });

  @override
  State<DetailPesananPage> createState() => _DetailPesananPageState();
}

class _DetailPesananPageState extends State<DetailPesananPage> {
  final int _selectedIndex = 1; // Tetap 1 (Riwayat)

  final PesananService _apiService = PesananService();
  late Future<Pesanan> _futureDetail;

  @override
  void initState() {
    super.initState();
    Intl.defaultLocale = 'id_ID';
    _futureDetail = _apiService.getDetailPesanan(widget.pesananId);
  }

  // Fungsi untuk 'Coba Lagi'
  void _cobaLagi() {
    setState(() {
      _futureDetail = _apiService.getDetailPesanan(widget.pesananId);
    });
  }

  Map<String, dynamic> _getStatusInfo(String? status) {
    switch (status?.toLowerCase()) {
      case 'selesai':
        return {'text': 'SELESAI', 'color': Colors.green[600]!};
      case 'ditolak':
        return {'text': 'DITOLAK', 'color': Colors.red[600]!};
      case 'dalam antrian':
        return {'text': 'DALAM ANTRIAN', 'color': const Color(0xFF56A1DA)};
      case 'menunggu persetujuan':
        return {'text': 'PERSETUJUAN', 'color': const Color(0xFFF1C94A)};
      default:
        return {'text': status?.toUpperCase() ?? 'N/A', 'color': Colors.grey};
    }
  }

  String _formatTanggal(DateTime dateTime) {
    try {
      return DateFormat('dd MMMM yyyy', 'id_ID').format(dateTime).toUpperCase();
    } catch (e) {
      return 'N/A';
    }
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    if (index == 0) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const BerandaPage(initialIndex: 0)),
            (route) => false,
      );
    } else if (index == 1) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else if (index == 2) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const BerandaPage(initialIndex: 2)),
            (route) => false,
      );
    } else if (index == 3) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Logout'),
          content: const Text('Yakin ingin keluar?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal')),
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final bottomSafe = mq.viewPadding.bottom;
    final textScale = mq.textScaler.scale(1.0).clamp(1.0, 1.2);
    final double topSafeMin = (size.height * 0.06).clamp(32.0, 64.0);
    const double navHeight = kBottomNavigationBarHeight;
    final double bottomContentPad =
        24 + navHeight + (bottomSafe > 0 ? bottomSafe * 0.6 : 12);
    final double titleFont = 18.0 * textScale;

    return Scaffold(
      backgroundColor: const Color(0xFFA7C1A8),
      body: FutureBuilder<Pesanan>(
        future: _futureDetail,
        builder: (context, snapshot) {
          // === KONDISI LOADING ===
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // === KONDISI ERROR ===
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Gagal memuat data:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                        onPressed: _cobaLagi, child: const Text('Coba Lagi'))
                  ],
                ),
              ),
            );
          }

          // === KONDISI SUKSES ===
          final pesanan = snapshot.data!;
          final statusInfo = _getStatusInfo(pesanan.status);

          return SafeArea(
            minimum: EdgeInsets.only(top: topSafeMin),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 12, 16, bottomContentPad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HeaderBack(
                      title: 'Detail Pesanan', fontSize: titleFont),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      BreadcrumbText(
                        text: 'Pesanan',
                        onTap: () {
                          Navigator.of(context).pop();
                        },
                      ),
                      const Text('  >  ',
                          style: TextStyle(fontSize: 12, color: Colors.black)),
                      const BreadcrumbText(text: 'Detail'),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Container Detail Pesanan
                  Container(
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
                            value: pesanan.noTiket,
                            width: 140),
                        const SizedBox(height: 6),
                        RowLabelValue(
                            label: 'KATEGORI',
                            value: pesanan.kategori.toUpperCase(),
                            width: 140),
                        const SizedBox(height: 6),
                        RowLabelValue(
                            label: 'TANGGAL',
                            value: _formatTanggal(pesanan.waktuDibuat),
                            width: 140),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const LabelBox(
                                text: 'STATUS TERAKHIR', width: 140),
                            const Text(' :  ',
                                style: TextStyle(color: Colors.white)),
                            _StatusPill(
                              text: statusInfo['text'],
                              color: statusInfo['color'],
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        RowLabelValue(
                          label: 'DESKRIPSI',
                          value: pesanan.deskripsi,
                          width: 140,
                        ),
                        const SizedBox(height: 6),
                        RowLabelValue(
                            label: 'ESTIMASI PENGERJAAN',
                            value: pesanan.estimasi.toUpperCase(),
                            width: 140),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  PressUnderlineText(
                    text: 'LIHAT LAPORAN TEKNISI',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => LaporanTeknisiPage(
                            pesananId: pesanan.id,
                          )),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar:
      BottomNavBar(selectedIndex: _selectedIndex, onTap: _onItemTapped),
    );
  }
}

// Widget Status Pill
class _StatusPill extends StatelessWidget {
  final String text;
  final Color color;
  const _StatusPill({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
      BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Text(
        text,
        style: const TextStyle(
            color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}