import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'detail_pesanan_page.dart';
import 'widgets/shared_widgets.dart';
import 'api/pesanan_service.dart';
import 'models/model_pesanan.dart';


class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final PesananService _apiService = PesananService();
  late Future<List<Pesanan>> _futureRiwayat;

  @override
  void initState() {
    super.initState();

    initializeDateFormatting('id_ID', null).then((_) {
      if (mounted) {
        setState(() {});
      }
    });
    _futureRiwayat = _apiService.getRiwayatData();
  }

  void _cobaLagi() {
    setState(() {
      _futureRiwayat = _apiService.getRiwayatData();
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
        return {'text': 'PERSETUJUAN', 'color': const Color(0x0fff1c9a)};
      default:
        return {'text': status?.toUpperCase() ?? 'N/A', 'color': Colors.grey};
    }
  }

  String _formatTanggal(DateTime dateTime) {
    try {
      return DateFormat('dd MMMM yyyy', 'id_ID').format(dateTime).toUpperCase();
    } catch (e) {
      debugPrint("Error Formatting Date: $e");
      return 'N/A';
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final bottomSafe = mq.viewPadding.bottom;
    final textScale = mq.textScaler.scale(1.0).clamp(1.0, 1.2);
    final double topSafeMin = (size.height * 0.06).clamp(32.0, 64.0);
    final double bottomContentPad =
        24 + (bottomSafe > 0 ? bottomSafe * 0.6 : 12);
    final double titleFont = 22.0 * textScale;
    final double subFont = 12.0 * textScale;

    return SafeArea(
      minimum: EdgeInsets.only(top: topSafeMin),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottomContentPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Riwayat Pesanan',
              style: TextStyle(
                  fontSize: titleFont,
                  fontWeight: FontWeight.bold,
                  color: Colors.black),
            ),
            const SizedBox(height: 12),
            Text('Pesanan',
                style: TextStyle(fontSize: subFont, color: Colors.black)),
            const SizedBox(height: 16),

            Expanded(
              child: FutureBuilder<List<Pesanan>>(
                future: _futureRiwayat,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                                'Gagal memuat data:\n${snapshot.error}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.redAccent)),
                            const SizedBox(height: 16),
                            ElevatedButton(
                                onPressed: _cobaLagi,
                                child: const Text('Coba Lagi'))
                          ],
                        ),
                      ),
                    );
                  }

                  final riwayatData = snapshot.data;
                  if (riwayatData == null || riwayatData.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          "Anda belum memiliki riwayat pesanan.",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15, color: Colors.black54),
                        ),
                      ),
                    );
                  }

                  // === KONDISI SUKSES DAN ADA DATA ===
                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: riwayatData.length,
                    itemBuilder: (context, index) {
                      final pesanan = riwayatData[index];
                      final statusInfo = _getStatusInfo(pesanan.status);
                      final noTiket = pesanan.noTiket;
                      final tanggal = _formatTanggal(pesanan.waktuDibuat);
                      final deskripsi = pesanan.deskripsi;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: _HistoryCard(
                          noTiket: noTiket,
                          tanggal: tanggal,
                          statusText: statusInfo['text'],
                          statusColor: statusInfo['color'],
                          deskripsi: deskripsi.replaceAll('\n', ' '),
                          onDetail: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => DetailPesananPage(
                                      pesananId: pesanan.id,
                                    )));
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final String noTiket;
  final String tanggal;
  final String statusText;
  final Color statusColor;
  final String deskripsi;
  final VoidCallback onDetail;

  const _HistoryCard({
    super.key,
    required this.noTiket,
    required this.tanggal,
    required this.statusText,
    required this.statusColor,
    required this.deskripsi,
    required this.onDetail,
  });

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final textScale = mq.textScaler.scale(1.0).clamp(1.0, 1.2);
    final labelFont = 12.0 * textScale;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onDetail,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF93AC9B),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RowLabelValue(
                  label: 'NO. TIKET', value: noTiket, fontSize: labelFont),
              const SizedBox(height: 6),
              RowLabelValue(
                  label: 'TANGGAL', value: tanggal, fontSize: labelFont),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  LabelBox(text: 'STATUS TERAKHIR', fontSize: labelFont),
                  const Text(' :  ', style: TextStyle(color: Colors.white)),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      statusText,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabelBox(text: 'DESKRIPSI', fontSize: labelFont),
                  const Text(' :  ', style: TextStyle(color: Colors.white)),
                  Expanded(
                      child: Text(deskripsi,
                          style: const TextStyle(color: Colors.white))),
                ],
              ),
              const SizedBox(height: 10),
              PressUnderlineText(
                text: 'LIHAT DETAIL',
                onTap: onDetail,
              ),
            ],
          ),
        ),
      ),
    );
  }
}