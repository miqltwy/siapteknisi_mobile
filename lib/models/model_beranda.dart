import 'model_pengguna.dart';
import 'model_pesanan.dart';

class BerandaData {
  final Pengguna pengguna;
  final List<Pesanan> pesananHariIni;

  BerandaData({
    required this.pengguna,
    required this.pesananHariIni,
  });

  factory BerandaData.fromJson(Map<String, dynamic> json) {

    final penggunaJson = json['pengguna'] as Map<String, dynamic>? ?? {};
    final Pengguna pengguna = Pengguna.fromJson(penggunaJson);

    final pesananListJson = json['data'] as List<dynamic>? ?? [];
    final List<Pesanan> pesananHariIni = pesananListJson
        .map((item) => Pesanan.fromJson(item as Map<String, dynamic>))
        .toList();

    return BerandaData(
      pengguna: pengguna,
      pesananHariIni: pesananHariIni,
    );
  }
}