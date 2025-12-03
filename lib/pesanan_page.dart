import 'package:flutter/material.dart';
import 'api/pesanan_service.dart';

class PesananPage extends StatefulWidget {
  const PesananPage({super.key});

  @override
  State<PesananPage> createState() => _PesananPageState();
}

class _PesananPageState extends State<PesananPage> {
  final PesananService _apiService = PesananService();
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _penggunaData;
  List<dynamic> _pesananData = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _apiService.getBerandaData();

      if (result['success']) {
        final data = result['data'];
        setState(() {
          _penggunaData = data['pengguna'];
          _pesananData = data['data'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = result['message'];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Terjadi kesalahan: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Map<String, dynamic> _getStatusInfo(String? status) {
    switch (status?.toLowerCase()) {
      case 'dalam antrian':
        return {'text': 'Dalam Antrian', 'color': const Color(0xFF56A1DA)};
      case 'menunggu persetujuan':
        return {'text': 'Menunggu Persetujuan', 'color': const Color(0xFFF1C94A)};
      case 'selesai':
        return {'text': 'Selesai', 'color': Colors.green[600]!};
      case 'ditolak':
        return {'text': 'Ditolak', 'color': Colors.red[600]!};
      default:
        return {'text': status ?? 'N/A', 'color': Colors.grey};
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final shortest = size.shortestSide;
    final isSmallPhone = shortest < 360 || size.height < 700;
    final bottomSafe = mq.viewPadding.bottom;
    final double topSafeMin = (size.height * 0.05).clamp(24.0, 48.0);
    const double navHeight = kBottomNavigationBarHeight;
    final double bottomContentPad =
        24 + navHeight + (bottomSafe > 0 ? bottomSafe * 0.6 : 12);

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Gagal memuat data: $_errorMessage',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.redAccent),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchData,
                child: const Text('Coba Lagi'),
              )
            ],
          ),
        ),
      );
    }

    return SafeArea(
      minimum: EdgeInsets.only(top: topSafeMin),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, bottomContentPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              margin: EdgeInsets.only(top: size.height * 0.02),
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.00),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.brown,
                    child: Icon(Icons.person, size: 35, color: Colors.white),
                  ),
                  SizedBox(width: size.width * 0.04),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Selamat Datang",
                        style: TextStyle(
                          fontSize: size.width * 0.045,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _penggunaData?['username'] ??  'Pengguna',
                        style: const TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 0),
              child: Divider(thickness: 1, color: Colors.black),
            ),

            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  "lib/img/hero.png",
                  width: double.infinity,
                  height: size.width * (isSmallPhone ? 0.5 : 0.55),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 14),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "PESANAN SAAT INI",
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0),
                child: _buildPesananList(),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPesananList() {
    if (_pesananData.isEmpty) {
      return const Center(
        child: Text(
          "Tidak ada pesanan untuk hari ini.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: Colors.black54),
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(), // Agar bisa di-scroll
      itemCount: _pesananData.length,
      separatorBuilder: (context, index) => const SizedBox(height: 14), // Pemisah antar item
      itemBuilder: (context, index) {
        final pesanan = _pesananData[index];
        final statusInfo = _getStatusInfo(pesanan['status']);
        final noTiket = pesanan['no_tiket']?.toString() ?? 'N/A';

        return _buildTicketCard(
          noTiket: noTiket,
          chipText: statusInfo['text'],
          chipColor: statusInfo['color'],
        );
      },
    );
  }

  Widget _buildTicketCard({
    required String noTiket,
    required String chipText,
    required Color chipColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF93AC9B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.6),),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.8),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "NO. TIKET",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  noTiket,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: chipColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              chipText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}