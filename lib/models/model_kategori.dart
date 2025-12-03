import 'package:flutter/foundation.dart';

class Kategori {
  final int id;
  final String nama;

  Kategori({
    required this.id,
    required this.nama,
  });

  factory Kategori.fromJson(Map<String, dynamic> json) {
    try {
      return Kategori(
        id: json['id_kategori'] ?? 0,
        nama: json['nama']?.toString() ?? 'Kategori Tidak Dikenal',
      );
    } catch (e) {
      debugPrint('Error parsing Kategori.fromJson: $e');
      return Kategori(
        id: 0,
        nama: 'Parse Error',
      );
    }
  }
}