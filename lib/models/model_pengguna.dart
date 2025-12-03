class Pengguna {
  final int id;
  final String username;
  final String email;

  Pengguna({
    required this.id,
    required this.username,
    required this.email,
  });

  // Factory untuk mengubah JSON (Map) menjadi objek Pengguna
  factory Pengguna.fromJson(Map<String, dynamic> json) {
    return Pengguna(
      id: json['id_user'] ?? 0,
      username: json['username']?.toString() ?? 'Pengguna',
      email: json['email']?.toString() ?? 'Tidak ada email',
    );
  }
}