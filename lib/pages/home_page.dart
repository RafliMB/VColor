import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Halo, User", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: 250,
                        child: Text("Selamat datang di VColor, Visualisasikan warna cat ke tembok secara real", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                      ),
                    ],
                  ),
                  GestureDetector(
                    // Navigasi ke Profile
                    onTap: () => Navigator.pushNamed(context, '/profile'),
                    child: const CircleAvatar(radius: 25, backgroundColor: Colors.white, child: Icon(Icons.person, color: Colors.grey)),
                  )
                ],
              ),
              const SizedBox(height: 24),
              GestureDetector(
                // Navigasi ke Search
                onTap: () => Navigator.pushNamed(context, '/search'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
                  child: Row(children: const [Icon(Icons.search, color: Colors.black), SizedBox(width: 10), Text("Cari warna", style: TextStyle(color: Colors.grey))]),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                height: 400,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  // Fix deprecated withOpacity -> withValues(alpha)
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: const Center(child: Text("contoh gambar\nvisualisasi", textAlign: TextAlign.center, style: TextStyle(color: Colors.black26, fontSize: 20, fontWeight: FontWeight.bold))),
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}