import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String _baseUrl = 'http://192.168.1.7:3000/api';

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'email': email,
          'password': password,
          'app_role': 'user'
        }),
      ).timeout(const Duration(seconds: 10)); // ✅ TAMBAHKAN TIMEOUT (10 Detik)

      // Cek response body sebelum decode
      if (response.body.isEmpty) {
        return {'success': false, 'message': 'Respon server kosong'};
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['token'] ?? '');
        // Pastikan konversi tipe data aman (terkadang id dikirim sebagai string)
        await prefs.setInt('id', data['id'] is String ? int.parse(data['id']) : data['id']);
        await prefs.setString('email', data['email'] ?? '');
        await prefs.setString('role', data['role'] ?? '');

        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Login Gagal'};
      }
    } on TimeoutException catch (_) {
      
      return {'success': false, 'message': 'Koneksi timeout. Server tidak merespons.'};
    } on SocketException catch (_) {
  
      return {'success': false, 'message': 'Tidak ada koneksi internet atau server tidak dapat dijangkau.'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}