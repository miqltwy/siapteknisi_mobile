import 'package:flutter/foundation.dart';

class Notifikasi {
  final int id;
  final String judul;
  final String pesan;
  final String status;
  final DateTime waktuDibuat;
  final String pengirimRole;

  Notifikasi({
    required this.id,
    required this.judul,
    required this.pesan,
    required this.status,
    required this.waktuDibuat,
    required this.pengirimRole,
  });

  factory Notifikasi.fromJson(Map<String, dynamic> json) {
    try {
      // Ambil nilai 'tipe' dari JSON
      final dbType = json['tipe']?.toString()?.toLowerCase();
      String roleString;

      // Mapping nilai ENUM ke String yang akan ditampilkan di UI
      switch (dbType) {
        case 'sistem':
          roleString = 'Sistem';
          break;
        case 'broadcast':
          roleString = 'Admin/Info';
          break;
        default:
          roleString = 'Pesan Umum';
      }

      DateTime parsedDate;
      if (json['waktu_dibuat'] != null) {
        parsedDate = DateTime.parse(json['waktu_dibuat']).toLocal();
      } else {
        parsedDate = DateTime.now();
      }


      return Notifikasi(
        id: json['id_notifikasi'] ?? 0,
        judul: json['judul']?.toString() ?? 'Notifikasi',
        pesan: json['pesan']?.toString() ?? '',
        status: json['status']?.toString() ?? 'unread',
        waktuDibuat: parsedDate,
        pengirimRole: roleString,
      );
    } catch (e) {
      debugPrint('Error parsing Notifikasi.fromJson: $e');
      return Notifikasi(
        id: 0,
        judul: 'Error Parsing',
        pesan: 'Gagal memuat notifikasi, data tidak valid.',
        status: 'read',
        waktuDibuat: DateTime.now(),
        pengirimRole: 'System Error',
      );
    }
  }
}