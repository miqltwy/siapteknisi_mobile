import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

class Pesanan {
  final int id;
  final String noTiket;
  final String status;
  final String deskripsi;
  final DateTime waktuDibuat;
  final String kategori;
  final String estimasi;

  Pesanan({
    required this.id,
    required this.noTiket,
    required this.status,
    required this.deskripsi,
    required this.waktuDibuat,
    required this.kategori,
    required this.estimasi,
  });

  String get tanggalDibuat {
    return DateFormat('yyyy-MM-dd').format(waktuDibuat);
  }

  // Atau format Indonesia (15 Jan 2024)
  String get tanggalDibuatIndo {
    return DateFormat('dd MMM yyyy', 'id_ID').format(waktuDibuat);
  }

  factory Pesanan.fromJson(Map<String, dynamic> json) {
    try {

      DateTime parsedDate;
      if (json['waktu_dibuat'] != null) {
        parsedDate = DateTime.parse(json['waktu_dibuat']).toLocal();
      } else {
        parsedDate = DateTime.now();
      }

      return Pesanan(
        id: json['id_booking'] ?? 0,
        noTiket: json['no_tiket']?.toString() ?? 'N/A',
        status: json['status']?.toString() ?? 'Unknown',
        deskripsi: json['deskripsi']?.toString() ?? 'Tidak ada deskripsi',
        waktuDibuat: parsedDate,
        kategori: json['kategori']?.toString() ?? 'Lainnya',
        estimasi: json['estimasi_pengerjaan']?.toString() ?? 'N/A',
      );
    } catch (e) {
      debugPrint('Error parsing Pesanan.fromJson: $e');
      return Pesanan(
        id: json['id_booking'] ?? 0,
        noTiket: json['no_tiket']?.toString() ?? 'Parse Error',
        status: 'Parse Error',
        deskripsi: 'Parse Error',
        waktuDibuat: DateTime.now(),
        kategori: 'Parse Error',
        estimasi: 'Parse Error',
      );
    }
  }
}