import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled1/models/model_pesanan.dart';
import 'package:untitled1/models/model_kategori.dart';
import 'package:untitled1/models/model_laporan.dart';
import 'package:untitled1/models/model_notifikasi.dart';

class PesananService {
  static const String _baseUrl = 'http://192.168.1.7:3000/api/users';

  // Fungsi getBerandaData()
  Future<Map<String, dynamic>> getBerandaData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token == null) {
      return {
        'success': false,
        'message': 'Token tidak ditemukan. Silakan login ulang.'
      };
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/home'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Gagal data'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung. $e'};
    }
  }

  // FUNGSI getRiwayatData()
  Future<List<Pesanan>> getRiwayatData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token == null) {
      throw Exception('Token tidak ditemukan. Silakan login ulang.');
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/riwayat-pesanan'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        List<dynamic> listJson = data['data'];

        List<Pesanan> daftarPesanan =
        listJson.map((json) => Pesanan.fromJson(json)).toList();

        return daftarPesanan;
      } else {
        throw Exception(data['message'] ?? 'Gagal mengambil data riwayat');
      }
    } catch (e) {
      throw Exception('Tidak dapat terhubung ke server. $e');
    }
  }

  // FUNGSI getDetailPesanan()
  Future<Pesanan> getDetailPesanan(int pesananId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token == null) {
      throw Exception('Token tidak ditemukan. Silakan login ulang.');
    }

    try {
      // Panggil endpoint /detail-pesanan/:id
      final response = await http.get(
        Uri.parse('$_baseUrl/detail-pesanan/$pesananId'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return Pesanan.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Gagal mengambil data detail');
      }
    } catch (e) {
      throw Exception('Tidak dapat terhubung ke server. $e');
    }
  }

  Future<List<Kategori>> getKategoriList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token == null) {
      throw Exception('Token tidak ditemukan.');
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/data-kategori'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Backend mengirim: { ..., data: [...] }
        List<dynamic> listJson = data['data'];
        // Ubah List<dynamic> (Map) menjadi List<Kategori>
        return listJson.map((json) => Kategori.fromJson(json)).toList();
      } else {
        throw Exception(data['message'] ?? 'Gagal memuat kategori');
      }
    } catch (e) {
      throw Exception('Tidak dapat terhubung ke server. $e');
    }
  }

  // FUNGSI UNTUK MEMBUAT PESANAN
  Future<Map<String, dynamic>> buatPesananBaru({
    required int kategoriId,
    required String deskripsi,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token == null) {
      throw Exception('Token tidak ditemukan.');
    }

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/buat-pesanan'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(<String, dynamic>{
          'kategori_id': kategoriId,
          'deskripsi': deskripsi,
        }),
      );

      final data = jsonDecode(response.body);

      // Backend mengirim { status: true, message: "..." }
      if (response.statusCode == 200 && data['status'] == true) {
        return {'success': true, 'message': data['message']};
      } else {
        throw Exception(data['message'] ?? 'Gagal membuat pesanan');
      }
    } catch (e) {
      throw Exception('Tidak dapat terhubung ke server. $e');
    }
  }

  Future<Laporan> getLaporan(int pesananId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token == null) {
      throw Exception('Token tidak ditemukan.');
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/laporan-pesanan/$pesananId'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (data['status'] == true && data['data'] != null) {
        return Laporan.fromJson(data['data']);
      } else if (data['data'] == null) {
        throw Exception('Laporan belum tersedia.');
      } else {
        throw Exception(data['message'] ?? 'Gagal mengambil data laporan');
      }
    } catch (e) {
      // Hapus "Exception:" di awal string agar UI lebih bersih
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<List<Notifikasi>> getNotifikasiList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token == null) {
      throw Exception('Token tidak ditemukan.');
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/notifikasi'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        List<dynamic> listJson = data['data'];
        return listJson.map((json) => Notifikasi.fromJson(json)).toList();
      } else {
        throw Exception(data['message'] ?? 'Gagal mengambil notifikasi');
      }
    } catch (e) {
      throw Exception('Tidak dapat terhubung ke server. $e');
    }
  }

  Future<void> markNotifikasiRead(int idNotif) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token == null) return;

    try {
      final response = await http.patch(
        Uri.parse('$_baseUrl/tandai-dibaca/$idNotif'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      // Cek apakah operasi berhasil berdasarkan status code atau respons body
      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        debugPrint('Gagal mark read (Status: ${response.statusCode}, '
            'Pesan: ${data['message'] ?? 'Unknown error'})');
      }

    } catch (e) {
      debugPrint('Gagal update status notifikasi: $e');
    }
  }
}