import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Container(width: 120, height: 120, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
              const SizedBox(height: 20),
              const Text("User", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text("user@gmail.com", style: TextStyle(fontSize: 14, color: Colors.grey[800])),
              TextButton.icon(
                // Navigasi ke Edit Profile
                onPressed: () => Navigator.pushNamed(context, '/edit_profile'),
                icon: const Icon(Icons.edit_outlined, size: 18, color: Colors.black), label: const Text("Edit", style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal)),
              ),
              const SizedBox(height: 10), const Divider(thickness: 1), const SizedBox(height: 30),
              GestureDetector(
                // Navigasi ke Favorite
                onTap: () => Navigator.pushNamed(context, '/favorite'),
                child: Container(color: Colors.transparent, child: Row(children: const [Icon(Icons.favorite_border), SizedBox(width: 16), Expanded(child: Text("Warna Favorit", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))), Icon(Icons.chevron_right)])),
              ),
              const SizedBox(height: 60),
              SizedBox(
                width: 200, height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.red, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                  // Logout -> Kembali ke Login & Hapus History
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false),
                  child: const Text("Keluar", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}