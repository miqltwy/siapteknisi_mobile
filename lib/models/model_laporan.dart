class Laporan {
  final String noTiket;
  final DateTime tanggal;
  final String catatan;
  final String namaTeknisi;
  final List<String> fotoUrls;

  Laporan({
    required this.noTiket,
    required this.tanggal,
    required this.catatan,
    required this.namaTeknisi,
    required this.fotoUrls,
  });

  factory Laporan.fromJson(Map<String, dynamic> json) {
    // ⚠️ GANTI IP INI SESUAI IP LAPTOP/SERVER ANDA
    // Jangan pakai localhost jika dijalankan di HP/Emulator Android (Gunakan 10.0.2.2 atau IP LAN)
    const String baseUrl = "http://192.168.1.7:3000/public/images/bukti/";

    List<String> urls = [];

    // Cek apakah data foto_urls ada dan tidak kosong
    if (json['foto_urls'] != null && json['foto_urls'].toString().isNotEmpty) {
      String rawUrls = json['foto_urls'].toString();

      urls = rawUrls.split(',').map((fileName) {
        // Hapus spasi dan gabungkan dengan Base URL
        return "$baseUrl${fileName.trim()}";
      }).toList();
    }

    return Laporan(
      noTiket: json['no_tiket']?.toString() ?? 'N/A',
      tanggal: DateTime.parse(
          json['tanggal']?.toString() ?? DateTime.now().toIso8601String()),
      catatan: json['catatan']?.toString() ?? 'Tidak ada catatan.',
      namaTeknisi: json['nama_teknisi']?.toString() ?? 'Teknisi',
      fotoUrls: urls,
    );
  }
}