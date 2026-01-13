import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:vcolor_app/services/database_service.dart';
import 'history_detail_page.dart';
import 'chat_page.dart';

// UBAH JADI STATEFULWIDGET
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  
  // --- FUNGSI REFRESH ---
  Future<void> _handleRefresh() async {
    // 1. Reload data User dari server Firebase Auth
    // Ini penting agar foto profil/nama yang baru diubah di Edit Profile terbaca di sini
    await FirebaseAuth.instance.currentUser?.reload();
    
    // 2. SetState kosong berguna untuk memicu build ulang halaman
    // sehingga tampilan mengambil data user terbaru
    if (mounted) {
      setState(() {});
    }
    
    // Opsional: Beri jeda sedikit agar animasi loading terasa natural
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: SafeArea(
        // --- WIDGET REFRESH INDICATOR ---
        child: RefreshIndicator(
          onRefresh: _handleRefresh, // Panggil fungsi saat ditarik
          color: Colors.black, // Warna loading spinner
          backgroundColor: Colors.white,
          
          child: SingleChildScrollView(
            // Physics ini PENTING agar bisa ditarik meski konten sedikit
            physics: const AlwaysScrollableScrollPhysics(), 
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- 1. HEADER (Greeting & Action Buttons) ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Sapaan
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Halo, ${user?.displayName?.split(' ')[0] ?? 'Desainer'}",
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black87,
                                  fontSize: 24,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Butuh inspirasi apa?",
                            style: TextStyle(color: Colors.grey[500], fontSize: 14),
                          ),
                        ],
                      ),
                    ),

                    // Action Buttons
                    Row(
                      children: [
                        // TOMBOL CHAT
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const ChatScreen()),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.grey.shade100),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.smart_toy_rounded,
                              color: Theme.of(context).primaryColor,
                              size: 24,
                            ),
                          ),
                        ),
                        
                        const SizedBox(width: 12),

                        // TOMBOL PROFIL
                        GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/profile'),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.grey.shade200,
                              backgroundImage: user?.photoURL != null
                                  ? NetworkImage(user!.photoURL!)
                                  : null,
                              child: user?.photoURL == null
                                  ? const Icon(Icons.person, color: Colors.grey)
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),

                // --- 2. KATEGORI CHIPS (Dinamis Firestore) ---
                StreamBuilder<List<String>>(
                  stream: DatabaseService(uid: user?.uid ?? '').categories,
                  builder: (context, snapshot) {
                    List<String> categories = [];
                    categories.add("Semua");
                    if (snapshot.hasData) {
                      categories.addAll(snapshot.data!);
                    }

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      clipBehavior: Clip.none, 
                      child: Row(
                        children: categories.map((category) {
                          final isSelected = category == "Semua"; 
                          return GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(
                                context, 
                                '/search', 
                                arguments: category 
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 12),
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF2C2C2C) : Colors.white,
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  if (!isSelected)
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.08),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                ],
                              ),
                              child: Text(
                                category,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.grey[600],
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 36),

                // --- 3. INSPIRASI (Pilihan Editor) ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Pilihan Editor",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/search', arguments: "Semua"),
                      child: Text(
                        "Lihat Semua",
                        style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                SizedBox(
                  height: 180,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    clipBehavior: Clip.none,
                    itemCount: 3,
                    separatorBuilder: (ctx, i) => const SizedBox(width: 16),
                    itemBuilder: (ctx, i) {
                      final colors = [
                        {"name": "Nordic Blue", "hex": 0xFF8FA3B8, "desc": "Ketenangan & Fokus"},
                        {"name": "Soft Clay", "hex": 0xFFD6A692, "desc": "Hangat & Nyaman"},
                        {"name": "Olive Green", "hex": 0xFF96A074, "desc": "Alami & Segar"},
                      ];
                      final colorData = colors[i];
                      final colorHex = Color(colorData['hex'] as int);

                      return GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, '/detail', arguments: colorData);
                        },
                        child: Container(
                          width: 140,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colorHex,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: colorHex.withValues(alpha: 0.4),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Align(
                                alignment: Alignment.topRight,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.arrow_outward_rounded, color: Colors.white, size: 16),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                colorData['name'] as String,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                colorData['desc'] as String,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 40),

                // --- 4. RIWAYAT DESAIN ---
                const Text(
                  "Riwayat Desain",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                user == null
                    ? const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("Silakan login")))
                    : StreamBuilder<List<Map<String, dynamic>>>(
                        stream: DatabaseService(uid: user.uid).scanHistory,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          
                          final historyList = snapshot.data ?? [];
                          if (historyList.isEmpty) return _buildEmptyState();

                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: historyList.length,
                            separatorBuilder: (ctx, i) => const SizedBox(height: 20),
                            itemBuilder: (ctx, i) {
                              final item = historyList[i];
                              return TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: 1),
                                duration: Duration(milliseconds: 600 + (i * 100)),
                                curve: Curves.easeOutCubic,
                                builder: (context, value, child) {
                                  return Transform.translate(
                                    offset: Offset(0, 30 * (1 - value)),
                                    child: Opacity(opacity: value, child: child),
                                  );
                                },
                                child: _buildHistoryItem(context, item, user),
                              );
                            },
                          );
                        },
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- WIDGET HELPER TETAP SAMA ---
  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Icon(Icons.palette_outlined, size: 48, color: Colors.grey[300]),
          const SizedBox(height: 12),
          Text("Belum ada riwayat", style: TextStyle(color: Colors.grey[400])),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(BuildContext context, Map<String, dynamic> item, User user) {
    return Dismissible(
      key: Key(item['id']),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(color: const Color(0xFFFFE5E5), borderRadius: BorderRadius.circular(24)),
        child: const Icon(Icons.delete_outline, color: Colors.red),
      ),
      onDismissed: (_) => DatabaseService(uid: user.uid).deleteScanHistory(item['id']),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => HistoryDetailPage(historyData: item)),
        ),
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.06),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.network(
                    item['image_url'],
                    width: 80, height: 80, fit: BoxFit.cover,
                    errorBuilder: (ctx, _, __) => Container(width: 80, height: 80, color: Colors.grey[100]),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item['color_name'] ?? "Warna Kustom",
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            width: 12, height: 12,
                            decoration: BoxDecoration(
                              color: Color(item['color_value']),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "#${Color(item['color_value']).value.toRadixString(16).substring(2).toUpperCase()}",
                            style: TextStyle(color: Colors.grey[600], fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}