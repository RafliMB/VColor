import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:ui';
import '../services/api_service.dart';
import '../services/database_service.dart';
import '../widgets/color_composition_widget.dart';
import '../services/storage_service.dart';

class HistoryDetailPage extends StatefulWidget {
  final Map<String, dynamic> historyData;
  final String documentId; 

  const HistoryDetailPage({
    super.key, 
    required this.historyData,
    required this.documentId, 
  });

  @override
  State<HistoryDetailPage> createState() => _HistoryDetailPageState();
}

class _HistoryDetailPageState extends State<HistoryDetailPage> {
  late String currentImageUrl;
  late String originalImageUrl;
  late Color currentColor;
  
  // Ganti variabel String biasa dengan TextEditingController untuk fitur edit
  late TextEditingController _titleController;

  bool isComparing = false;
  bool isProcessing = false;
  bool canRecolor = false;
  bool hasChanges = false; 

  // Info Cat (Placeholder)
  Map<String, String> paintInfo = {
    "code": "#FFFFFF",
    "product": "Kode Warna",
  };

// Daftar warna lengkap (Preset Cat Dinding)
  final List<Color> colorOptions = [
    // --- NETRAL & PUTIH ---
    Colors.white,
    const Color(0xFFF5F5DC), // Beige
    const Color(0xFFFFFDD0), // Cream
    const Color(0xFFFFFFF0), // Ivory
    const Color(0xFFE0E0E0), // Light Grey
    Colors.grey,
    Colors.blueGrey,
    const Color(0xFF212121), // Dark Charcoal
    Colors.black,

    // --- COKLAT & HANGAT ---
    const Color(0xFFD7CCC8), // Light Brown
    const Color(0xFF8D6E63), // Brown
    const Color(0xFF5D4037), // Dark Brown
    const Color(0xFF795548), // Coffee
    const Color(0xFFFFCCBC), // Peach

    // --- MERAH & PINK ---
    Colors.redAccent,
    const Color(0xFFD32F2F), // Red Bold
    const Color(0xFFE91E63), // Pink
    const Color(0xFFFFC0CB), // Soft Pink
    const Color(0xFFFF80AB), // Rose

    // --- KUNING & ORANYE ---
    const Color(0xFFFFF9C4), // Light Yellow
    Colors.yellow,
    Colors.amber,
    Colors.orangeAccent,
    const Color(0xFFFF5722), // Deep Orange
    const Color(0xFFFFD700), // Gold

    // --- HIJAU ---
    const Color(0xFFDCEDC8), // Light Green
    Colors.lightGreen,
    Colors.green,
    const Color(0xFF388E3C), // Forest Green
    Colors.teal,
    const Color(0xFF004D40), // Dark Teal
    Colors.lime,
    const Color(0xFF558B2F), // Olive

    // --- BIRU ---
    const Color(0xFFBBDEFB), // Pale Blue
    Colors.lightBlueAccent,
    Colors.blue,
    const Color(0xFF1565C0), // Blue Bold
    const Color(0xFF0D47A1), // Navy Blue
    const Color(0xFF40E0D0), // Turquoise
    Colors.cyan,

    // --- UNGU ---
    const Color(0xFFE1BEE7), // Lavender
    const Color(0xFFBA68C8), // Medium Purple
    Colors.deepPurpleAccent,
    const Color(0xFF4A148C), // Dark Purple
    const Color(0xFF7B1FA2), // Violet
  ];

  @override
  void initState() {
    super.initState();
    currentImageUrl = widget.historyData['image_url'] ?? '';
    originalImageUrl = widget.historyData['original_url'] ?? '';
    currentColor = Color(widget.historyData['color_value'] ?? 0xFFFFFFFF);
    
    // 1. Inisialisasi Controller dengan nama dari database
    _titleController = TextEditingController(
      text: widget.historyData['color_name'] ?? 'Warna Tanpa Nama'
    );

    final maskId = widget.historyData['mask_id'];
    final sourceId = widget.historyData['source_id'];

    if (maskId != null && maskId.toString().isNotEmpty && sourceId != null && sourceId.toString().isNotEmpty) {
      canRecolor = true;
    }
    _generatePaintInfo(currentColor);
  }

  @override
  void dispose() {
    _titleController.dispose(); // Jangan lupa dispose controller
    super.dispose();
  }

  void _generatePaintInfo(Color c) {
    String hexCode = '#${c.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
    if (mounted) {
      setState(() {
        paintInfo = {
          "code": hexCode,
          "product": "Hex Color",
        };
      });
    }
  }

  Future<void> _updateColor(Color color) async {
    if (!canRecolor || isProcessing) return;
    if (currentColor.value == color.value) return;

    setState(() {
      isProcessing = true;
      currentColor = color;
      _generatePaintInfo(color);
    });

    try {
      String hexColor = '#${color.value.toRadixString(16).padLeft(8, '0').substring(2)}';

      final result = await ApiService().recolorImage(
        maskId: widget.historyData['mask_id'],
        sourceId: widget.historyData['source_id'],
        hexColor: hexColor,
      );

      if (!mounted) return;

      setState(() {
        currentImageUrl = result['result_url'] + "?t=${DateTime.now().millisecondsSinceEpoch}";
        hasChanges = true;
        
        // 2. PERUBAHAN: Hapus baris yang mengubah nama otomatis
        // colorName = "Warna Baru ..."; <--- DIHAPUS
      });

    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal update warna: $e")));
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  Future<void> _updateExistingHistory() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => isProcessing = true);

    try {
      String finalImageUrl = currentImageUrl;

      // 1. CEK: Apakah gambar masih menggunakan link sementara (bukan Cloudinary)?
      // Link Cloudinary biasanya mengandung "cloudinary.com"
      if (!currentImageUrl.contains("cloudinary.com")) {
        
        // 2. Jika iya, upload dulu ke Cloudinary
        String? permanentUrl = await StorageService().uploadImageFromUrl(
          currentImageUrl, 
          "history_visualizations" // Nama folder di Cloudinary
        );

        if (permanentUrl != null) {
          finalImageUrl = permanentUrl; // Pakai link baru yang permanen
        }
      }

      // 3. Simpan link PERMANEN ke Firestore
      await DatabaseService(uid: user.uid).updateHistory(
        docId: widget.documentId, 
        imageUrl: finalImageUrl, // Gunakan URL final
        colorName: _titleController.text,
        colorValue: currentColor.value,
      );

      if (!mounted) return;

      // Update state agar tampilan menggunakan link baru
      setState(() {
        currentImageUrl = finalImageUrl;
        hasChanges = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Riwayat berhasil diperbarui & disimpan permanen!"),
          backgroundColor: Colors.green,
        ),
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal menyimpan: $e")));
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    final bool isDarkColor = currentColor.computeLuminance() < 0.5;
    final double headerHeight = MediaQuery.of(context).size.height * 0.50;

    return Scaffold(
      backgroundColor: Colors.white,
      // Tombol simpan muncul jika ada perubahan warna ATAU perubahan teks
      floatingActionButton: hasChanges 
          ? FloatingActionButton.extended(
              onPressed: isProcessing ? null : _updateExistingHistory,
              backgroundColor: Colors.black,
              icon: const Icon(Icons.save_as_rounded, color: Colors.white),
              label: const Text("Simpan Perubahan", style: TextStyle(color: Colors.white)),
            )
          : null,
      body: Stack(
        children: [
          // 1. GAMBAR HEADER
          Positioned(
            top: 0, left: 0, right: 0, height: headerHeight,
            child: GestureDetector(
              onLongPressStart: (_) {
                if (originalImageUrl.isNotEmpty) setState(() => isComparing = true);
              },
              onLongPressEnd: (_) => setState(() => isComparing = false),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    isComparing ? originalImageUrl : currentImageUrl,
                    fit: BoxFit.cover,
                  ),
                  Positioned.fill(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
                      child: Container(color: Colors.black.withOpacity(0.4)),
                    ),
                  ),
                  Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Image.network(
                        isComparing ? originalImageUrl : currentImageUrl,
                        key: ValueKey(isComparing ? "orig" : currentImageUrl),
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(child: CircularProgressIndicator(color: Colors.white));
                        },
                        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.white, size: 50),
                      ),
                    ),
                  ),
                  if (isProcessing)
                    Container(
                      color: Colors.black54,
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(color: Colors.white),
                            SizedBox(height: 10),
                            Text("Memproses...", style: TextStyle(color: Colors.white))
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Tombol Back
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.black38,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // 2. BOTTOM SHEET INFO
          Positioned.fill(
            top: headerHeight - 30,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))],
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40, height: 4,
                        decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 4. JUDUL YANG BISA DIEDIT
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _titleController,
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: "Beri nama warna ini...",
                              hintStyle: TextStyle(color: Colors.grey),
                              suffixIcon: Icon(Icons.edit, color: Colors.black26),
                            ),
                            onChanged: (val) {
                              // Aktifkan tombol simpan jika user mengetik
                              if (!hasChanges) {
                                setState(() => hasChanges = true);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    Text(
                      hasChanges ? "Belum disimpan" : "Tersimpan",
                      style: TextStyle(color: hasChanges ? Colors.orange : Colors.grey),
                    ),

                    const SizedBox(height: 30),

                    // Info Warna Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: currentColor,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [BoxShadow(color: currentColor.withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 8))],
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                           Text(
                             paintInfo['product']!, 
                             style: TextStyle(
                               color: isDarkColor ? Colors.white70 : Colors.black54,
                               fontSize: 14,
                             )
                           ),
                           Text(
                             paintInfo['code']!, 
                             style: TextStyle(
                               color: isDarkColor ? Colors.white : Colors.black87, 
                               fontSize: 28, 
                               fontWeight: FontWeight.bold
                             )
                           ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Widget Komposisi Warna
                    ColorCompositionWidget(targetColor: currentColor),

                    const SizedBox(height: 30),

                    // Color Picker
                    if (canRecolor) ...[
                      const Text("Ubah Warna", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 60,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: colorOptions.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 16),
                          itemBuilder: (context, index) {
                            final color = colorOptions[index];
                            final isSelected = currentColor.value == color.value;
                            return GestureDetector(
                              onTap: () => _updateColor(color),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: isSelected ? 60 : 50,
                                height: isSelected ? 60 : 50,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: isSelected ? Colors.black87 : Colors.grey.shade200, width: 2),
                                ),
                                child: isSelected ? const Icon(Icons.check, color: Colors.white) : null,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 80), 
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}