import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../constants.dart';
import '../services/database_service.dart';

class ColorDetailScreen extends StatelessWidget {
  const ColorDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Mengambil argumen dari halaman sebelumnya
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final String colorName = args['name'];
    final Color color = args['color'];
    
    // 2. Mengambil User ID saat ini untuk akses database
    final User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Bagian Header Warna Besar
          Container(
            height: MediaQuery.of(context).size.height * 0.4,
            width: double.infinity,
            color: color,
            child: SafeArea(
              child: Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
          
          // Bagian Detail dan Konten
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(24.0),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(colorName, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text("NP AC 2050 A", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 12),

                  // 3. Logika Tombol Favorit (Terhubung ke Database)
                  if (user != null)
                    StreamBuilder<bool>(
                      stream: DatabaseService(uid: user.uid).isFavorite(colorName),
                      builder: (context, snapshot) {
                        // Jika data belum siap, anggap belum favorit (false)
                        bool isFav = snapshot.data ?? false;
                        
                        return InkWell(
                          onTap: () async {
                            if (isFav) {
                              await DatabaseService(uid: user.uid).removeFavorite(colorName);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Dihapus dari favorit"), duration: Duration(seconds: 1)),
                                );
                              }
                            } else {
                              await DatabaseService(uid: user.uid).addFavorite(colorName, color.toARGB32());
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Ditambahkan ke favorit"), duration: Duration(seconds: 1)),
                                );
                              }
                            }
                          },
                          child: Row(
                            children: [
                              Icon(
                                isFav ? Icons.favorite : Icons.favorite_border,
                                color: isFav ? Colors.red : Colors.black,
                                size: 28,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isFav ? "Hapus dari Favorit" : "Tambahkan ke Favorit",
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                        );
                      }
                    )
                  else
                    // Tampilan jika user belum login (Opsional)
                    const Row(children: [Icon(Icons.favorite_border, color: Colors.grey), SizedBox(width: 8), Text("Login untuk simpan favorit", style: TextStyle(color: Colors.grey))]),

                  const SizedBox(height: 24),
                  
                  // Info Teknis Warna
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text("#FFFOOC", style: TextStyle(fontWeight: FontWeight.bold)),
                    const Text("Gloss", style: TextStyle(fontWeight: FontWeight.bold)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(20)),
                      child: const Text("Copy"),
                    )
                  ]),
                  
                  const Divider(height: 40),
                  
                  // Ketersediaan Produk
                  const Text("Tersedia dalam", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  _buildCheckItem("Vinilex 5000", true),
                  _buildCheckItem("Spot-less Plus", true),
                  _buildCheckItem("Weatherbond", false),
                  
                  const Spacer(),
                  
                  // 4. Tombol Visualisasi (Mengirim Arguments ke Halaman Kamera)
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.darkButton,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                      onPressed: () {
                        // Navigasi ke halaman visualisasi dengan membawa data warna
                        Navigator.pushNamed(
                          context, 
                          '/visualization',
                          arguments: {
                            'name': colorName,
                            'color': color,
                          }
                        );
                      },
                      child: const Text("Visualisasikan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckItem(String text, bool isAvailable) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(isAvailable ? Icons.check : Icons.close, size: 20, color: Colors.black),
          const SizedBox(width: 10),
          Text(text, style: const TextStyle(fontSize: 15)),
        ],
      ),
    );
  }
}