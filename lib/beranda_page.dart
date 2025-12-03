import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'form_tambah_page.dart';
import 'riwayat_page.dart';
import 'notifikasi_page.dart';
import 'next_screen.dart'; // Navigasi ke login
import 'pesanan_page.dart'; // ✅ File baru yang berisi konten Anda

class BerandaPage extends StatefulWidget {
  // 1. Tambahkan parameter ini
  final int initialIndex;
  // 2. Ubah constructor
  const BerandaPage({super.key, this.initialIndex = 0});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  int _selectedIndex = 0;
  bool _navigating = false; // Tetap dipakai untuk FAB & Logout

  @override
  void initState() {
    super.initState();
    // 4. Set selectedIndex dari widget
    _selectedIndex = widget.initialIndex;
  }

  // ✅ Daftar halaman yang akan ditampilkan di body
  final List<Widget> _pages = const [
    PesananPage(), // Konten dari file 'PesananPage' lama Anda
    RiwayatPage(),
    NotifikasiPage(),
  ];

  void _onItemTapped(int index) {
    // 1. Logika untuk Logout (Indeks 3)
    if (index == 3) {
      if (_navigating) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Logout'),
          content: const Text('Yakin ingin keluar?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                final navigator = Navigator.of(context);

                //  PROSES HAPUS TOKEN (ASYNC)
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();


                navigator.pop();

                navigator.pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const NextScreen()),
                      (route) => false,
                );
              },
              child: const Text('Ya'),
            ),
          ],
        ),
      );
    }
    // 2. Logika untuk pindah halaman (Indeks 0, 1, 2)
    else if (_selectedIndex != index) {
      // ✅ Cukup ubah state, tidak perlu Navigator.push()
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  // Logika untuk FAB tetap sama, karena ini MENDORONG halaman baru
  void _pushTambah() {
    if (_navigating) return;
    setState(() => _navigating = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const Halamantambah()),
      ).whenComplete(() {
        if (!mounted) return;
        setState(() => _navigating = false);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA7C1A8),

      // ✅ INI KUNCINYA: Body sekarang dinamis berdasarkan _selectedIndex
      body: _pages[_selectedIndex],

      // ✅ Tampilkan FAB hanya jika di halaman Beranda (indeks 0)
      floatingActionButton: _selectedIndex == 0
          ? Transform.translate(
        offset: const Offset(0, -22),
        transformHitTests: true,
        child: GestureDetector(
          onTap: _pushTambah, // Panggil fungsi _pushTambah
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF819A91),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child:
            const Center(child: Icon(Icons.add, color: Colors.white, size: 40)),
          ),
        ),
      )
          : null, // ✅ Jangan tampilkan FAB di halaman lain
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      // 🔹 Bottom Navigation Bar (Tidak berubah)
      bottomNavigationBar: BottomAppBar(
        color: const Color(0xFF819A91),
        elevation: 8,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              _buildNavItem(Icons.home, "Beranda", 0),
              _buildNavItem(Icons.history, "Riwayat", 1),
              _buildNavItem(Icons.notifications, "Notifikasi", 2),
              _buildNavItem(Icons.logout, "Logout", 3),
            ],
          ),
        ),
      ),
    );
  }

  // ==== Widget Bantu ====

  Widget _buildNavItem(IconData icon, String label, int index) {
    // ✅ Logika 'active' sekarang berdasarkan _selectedIndex
    final bool active = _selectedIndex == index;
    return InkWell(
      onTap: () => _onItemTapped(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, color: active ? Colors.white : Colors.black),
          Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : Colors.black,
              fontSize: 12,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}