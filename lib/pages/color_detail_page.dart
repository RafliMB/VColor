import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Tambahan Import
import 'package:vcolor_app/services/database_service.dart'; // Tambahan Import

class ColorDetailScreen extends StatelessWidget {
  const ColorDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Menerima data arguments
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final String colorName = args?['name'] ?? "Warna Tanpa Nama";
    final int colorValue = args?['hex'] ?? 0xFFCCCCCC;
    final String desc = args?['desc'] ?? "Deskripsi warna tidak tersedia.";
    final Color color = Color(colorValue);

    // Ambil User yang sedang login
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // --- HEADER APP BAR ---
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: color,
            elevation: 0,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.black12,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: color,
                child: Center(
                  child: Icon(
                    Icons.format_quote_rounded,
                    size: 80,
                    color: Colors.white.withOpacity(0.2),
                  ),
                ),
              ),
            ),
          ),

          // --- KONTEN DETAIL ---
          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      colorName,
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.black87),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      desc,
                      style: TextStyle(fontSize: 16, color: Colors.grey[600], height: 1.5),
                    ),

                    const SizedBox(height: 40),

                    // KARTU HEX CODE
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FD),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("HEX CODE", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[400])),
                              const SizedBox(height: 4),
                              Text(
                                "#${colorValue.toRadixString(16).substring(2).toUpperCase()}",
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: "#${colorValue.toRadixString(16).substring(2).toUpperCase()}"));
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Kode warna disalin!")));
                            },
                            icon: const Icon(Icons.copy_all_rounded, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // TOMBOL VISUALISASI
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            '/visualization',
                            arguments: {'color': Color(colorValue), 'name': colorName},
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black87,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        icon: const Icon(Icons.camera_alt_outlined, color: Colors.white),
                        label: const Text("Coba Visualisasikan", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // --- TOMBOL FAVORIT (DIPERBAIKI) ---
                    if (user != null)
                      StreamBuilder<bool>(
                        stream: DatabaseService(uid: user.uid).isFavorite(colorName),
                        builder: (context, snapshot) {
                          // Cek apakah warna sudah difavoritkan
                          final bool isFav = snapshot.data ?? false;

                          return Center(
                            child: TextButton.icon(
                              onPressed: () async {
                                if (isFav) {
                                  // HAPUS
                                  await DatabaseService(uid: user.uid).removeFavorite(colorName);
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Dihapus dari favorit")));
                                } else {
                                  // SIMPAN
                                  await DatabaseService(uid: user.uid).addFavorite(colorName, colorValue);
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Disimpan ke favorit!")));
                                }
                              },
                              // Ganti Icon: Merah Penuh jika Fav, Abu Border jika tidak
                              icon: Icon(
                                isFav ? Icons.favorite : Icons.favorite_border_rounded,
                                color: isFav ? Colors.red : Colors.grey,
                              ),
                              label: Text(
                                isFav ? "Hapus dari Favorit" : "Simpan ke Favorit",
                                style: TextStyle(color: isFav ? Colors.red : Colors.grey),
                              ),
                            ),
                          );
                        },
                      )
                    else
                      const Center(
                        child: Text("Login untuk menyimpan favorit", style: TextStyle(color: Colors.grey)),
                      ),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}