import 'package:flutter/material.dart';
import 'package:untitled1/api/pesanan_service.dart';
import 'package:untitled1/models/model_notifikasi.dart';

class NotifikasiPage extends StatefulWidget {
  const NotifikasiPage({super.key});

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  final PesananService _apiService = PesananService();
  late Future<List<Notifikasi>> _futureNotifikasi;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _futureNotifikasi = _apiService.getNotifikasiList();
  }

  Future<void> _refresh() async {
    setState(() {
      _loadData();
    });
    // Tunggu future selesai agar loading indicator behavior benar
    try {
      await _futureNotifikasi;
    } catch (e) {
      debugPrint("Refresh error: $e");
    }
  }

  String _formatDate(DateTime date) {
    const hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    final namaHari = hari[(date.weekday - 1) % 7];
    final namaBulan = bulan[date.month - 1];
    String two(int n) => n < 10 ? '0$n' : '$n';
    final jam = '${two(date.hour)}:${two(date.minute)}';

    return '$namaHari, ${two(date.day)} $namaBulan ${date.year} • $jam WIB';
  }

  String _formatDateTile(DateTime date) {
    const hari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    String two(int n) => n < 10 ? '0$n' : '$n';
    final h = hari[(date.weekday - 1) % 7];
    final b = bulan[date.month - 1];
    final jam = '${two(date.hour)}:${two(date.minute)}';
    return '$h, ${two(date.day)} $b ${date.year} · $jam';
  }

  // === LOGIKA PENTING: MARK READ & SHOW DETAIL ===
  void _markAsReadAndShowDetail(Notifikasi item) async {
    final status = item.status.toLowerCase();
    // Cek apakah status termasuk 'baru', 'unread', atau 'belum dibaca'
    final isUnread = status.contains('baru') ||
        status.contains('unread') ||
        status.contains('belum');

    if (isUnread) {
      // Panggil API untuk update status di database
      await _apiService.markNotifikasiRead(item.id);
      // Refresh UI agar pindah ke 'Sudah Dibaca'
      if (mounted) {
        _refresh();
      }
    }

    if (mounted) {
      _showDetailCard(item);
    }
  }

  // ==== POPUP DETAIL NOTIF ====
  void _showDetailCard(Notifikasi item) {
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final textScale = mq.textScaler.scale(1.0).clamp(1.0, 1.2);
    final waktu = _formatDate(item.waktuDibuat);

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        const cardColor = Color(0xFF819A91);
        final dialogWidth = size.width.clamp(280.0, 520.0) * 0.88;
        final labelFont = 16.0 * textScale;
        final smallFont = 12.0 * textScale;
        final bodyFont = 14.0 * textScale;

        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: dialogWidth,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withAlpha(51), // Opacity 0.2
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min, // Penting agar tidak overflow height
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: Icon & Judul
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.black,
                        child: Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: FittedBox(
                            child: Text(
                              item.pengirimRole,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.judul,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: labelFont,
                                )),
                            const SizedBox(height: 2),
                            Text(
                              item.pengirimRole,
                              style: TextStyle(
                                color: Colors.white.withAlpha(230), // Opacity 0.9
                                fontSize: smallFont,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Body Pesan (Scrollable jika terlalu panjang untuk menghindari overflow)
                  Flexible(
                    child: SingleChildScrollView(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(31), // Opacity 0.12
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.pesan,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: bodyFont,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Footer: Waktu
                  Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 16, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        waktu,
                        style: TextStyle(
                          color: Colors.white.withAlpha(242), // Opacity 0.95
                          fontSize: 12.5 * textScale,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Tombol Tutup
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.black.withAlpha(31), // Opacity 0.12
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Tutup'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final shortest = mq.size.shortestSide;
    final bottomSafe = mq.viewPadding.bottom;
    final textScale = mq.textScaler.scale(1.0).clamp(1.0, 1.2);
    final isSmallPhone = shortest < 360 || mq.size.height < 700;
    final double topSafeMin = (mq.size.height * 0.06).clamp(32.0, 64.0);

    // Fix Overflow: Tambahkan padding bawah lebih besar
    final double bottomContentPad = 24 + (bottomSafe > 0 ? bottomSafe * 0.8 : 20);

    final double gapSmall = isSmallPhone ? 10 : 12;
    final double sectionGap = isSmallPhone ? 14 : 18;
    final double titleFont = 22.0 * textScale;
    final double sectionFont = 16.0 * textScale;

    return SafeArea(
      minimum: EdgeInsets.only(top: topSafeMin),
      child: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Notifikasi>>(
          future: _futureNotifikasi,
          builder: (context, snapshot) {
            // === KONDISI LOADING ===
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            // === KONDISI ERROR ===
            if (snapshot.hasError) {
              debugPrint('API Error: ${snapshot.error}');
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Gagal memuat notifikasi:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                        onPressed: _refresh, child: const Text('Coba Lagi'))
                  ],
                ),
              );
            }

            final allNotif = snapshot.data ?? [];
            final terbaru = <Notifikasi>[];
            final dibaca = <Notifikasi>[];

            // === LOGIKA FILTER (FIXED) ===
            for (var n in allNotif) {
              final s = n.status.toLowerCase();
              // Logic: Jika mengandung 'read', 'sudah', atau 'dibaca', maka masuk LIST DIBACA
              if (s.contains('read') || s.contains('sudah') || s == 'dibaca') {
                dibaca.add(n);
              }
              // Logic: Jika mengandung 'baru', 'unread', atau 'belum', maka masuk LIST TERBARU
              else if (s.contains('baru') || s.contains('unread') || s.contains('belum')) {
                terbaru.add(n);
              }
              // Fallback: Jika status aneh, masukkan ke Terbaru agar user tetap lihat
              else {
                debugPrint('Fallback status: ${n.status} -> Masuk Terbaru');
                terbaru.add(n);
              }
            }

            // Urutkan agar yang tanggalnya paling baru ada di atas
            terbaru.sort((a, b) => b.waktuDibuat.compareTo(a.waktuDibuat));
            dibaca.sort((a, b) => b.waktuDibuat.compareTo(a.waktuDibuat));

            // === KONDISI DATA KOSONG ===
            if (terbaru.isEmpty && dibaca.isEmpty) {
              return Center(
                child: Text(
                  "Belum ada notifikasi.",
                  style: TextStyle(fontSize: 16 * textScale, color: Colors.grey),
                ),
              );
            }

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 16, 16, bottomContentPad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notifikasi',
                    style: TextStyle(
                        fontSize: titleFont, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // === LIST TERBARU ===
                  if (terbaru.isNotEmpty) ...[
                    Text('Terbaru (${terbaru.length})',
                        style: TextStyle(fontSize: sectionFont, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    ...terbaru.map((item) => Padding(
                      padding: EdgeInsets.only(bottom: gapSmall),
                      child: _NotifTile(
                        role: item.pengirimRole,
                        name: item.judul,
                        subtitle: item.pesan,
                        isRead: false,
                        timeString: _formatDateTile(item.waktuDibuat),
                        // Saat diklik, tandai baca lalu refresh
                        onTap: () => _markAsReadAndShowDetail(item),
                        compact: isSmallPhone,
                        textScale: textScale,
                      ),
                    )),
                    SizedBox(height: sectionGap),
                  ],

                  // === LIST SUDAH DIBACA ===
                  if (dibaca.isNotEmpty) ...[
                    Text('Sudah dibaca',
                        style: TextStyle(fontSize: sectionFont, color: Colors.grey[700])),
                    const SizedBox(height: 10),
                    ...dibaca.map((item) => Padding(
                      padding: EdgeInsets.only(bottom: gapSmall),
                      child: _NotifTile(
                        role: item.pengirimRole,
                        name: item.judul,
                        subtitle: item.pesan,
                        isRead: true,
                        timeString: _formatDateTile(item.waktuDibuat),
                        // Tidak perlu mark read lagi
                        onTap: () => _showDetailCard(item),
                        compact: isSmallPhone,
                        textScale: textScale,
                      ),
                    )),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ===== WIDGET TILE (Style Fixed) =====
class _NotifTile extends StatelessWidget {
  final String role;
  final String name;
  final String subtitle;
  final bool isRead;
  final String timeString;
  final VoidCallback? onTap;
  final bool compact;
  final double textScale;

  const _NotifTile({
    required this.role,
    required this.name,
    required this.subtitle,
    required this.isRead,
    required this.timeString,
    this.onTap,
    this.compact = false,
    this.textScale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final pad = compact ? const EdgeInsets.all(10) : const EdgeInsets.all(12);
    final nameFont = (compact ? 14.0 : 14.5) * textScale;
    final timeFont = 11.5 * textScale;
    final subtitleFont = 12.0 * textScale;

    // Warna dasar
    const baseColor = Color(0xFF819A91);
    const readColor = Color(0xB3819A91); // Agak transparan untuk yg sudah dibaca

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: pad,
        decoration: BoxDecoration(
          color: isRead ? readColor : baseColor,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(25),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: compact ? 20 : 22,
              backgroundColor: Colors.white24,
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    role,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12 * textScale,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: isRead ? FontWeight.w400 : FontWeight.w700,
                            fontSize: nameFont,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        timeString,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: timeFont,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withAlpha(230),
                      fontSize: subtitleFont,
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
}