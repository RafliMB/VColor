import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:vcolor_app/widgets/color_composition_widget.dart'; // Pastikan import ini ada

class ColorDetectorPage extends StatefulWidget {
  const ColorDetectorPage({super.key});

  @override
  State<ColorDetectorPage> createState() => _ColorDetectorPageState();
}

class _ColorDetectorPageState extends State<ColorDetectorPage> {
  File? _image;
  Color? _detectedColor;
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  // 1. Ambil Gambar (Kamera / Galeri)
  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80, // Kompres sedikit biar cepat
      );

      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
          _detectedColor = null; // Reset warna lama
        });
        _extractColor();
      }
    } catch (e) {
      debugPrint("Error pick image: $e");
    }
  }

  // 2. Ekstrak Warna Dominan
  Future<void> _extractColor() async {
    if (_image == null) return;

    setState(() => _isLoading = true);
    
    // Analisis warna dominan dari gambar
    final PaletteGenerator generator = await PaletteGenerator.fromImageProvider(
      FileImage(_image!),
      size: const Size(200, 200), // Resize untuk performa
    );

    // Prioritas pengambilan warna
    Color color = generator.dominantColor?.color ?? 
                  generator.vibrantColor?.color ?? 
                  generator.mutedColor?.color ??
                  Colors.white;

    setState(() {
      _detectedColor = color;
      _isLoading = false;
    });
  }

  // Helper Copy Hex
  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Kode warna disalin!"),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Tentukan tinggi header (45% layar)
    final double headerHeight = MediaQuery.of(context).size.height * 0.45;
    final String hexCode = _detectedColor != null
        ? '#${_detectedColor!.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}'
        : '-';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD), // Warna background tema aplikasi
      body: Stack(
        children: [
          // ---------------------------------------------
          // 1. AREA GAMBAR (HEADER)
          // ---------------------------------------------
          Positioned(
            top: 0, left: 0, right: 0,
            height: _image == null ? MediaQuery.of(context).size.height : headerHeight,
            child: _image != null
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(_image!, fit: BoxFit.cover),
                      // Overlay gelap di bawah agar status bar terbaca
                      Container(color: Colors.black12), 
                    ],
                  )
                : Container(
                    color: Colors.grey[200],
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined, size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          "Belum ada foto",
                          style: TextStyle(color: Colors.grey[500], fontSize: 16),
                        ),
                      ],
                    ),
                  ),
          ),

          // Tombol Back (Floating)
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white.withOpacity(0.9),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black87),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // ---------------------------------------------
          // 2. HASIL ANALISIS (BOTTOM SHEET STYLE)
          // ---------------------------------------------
          if (_image != null)
            Positioned.fill(
              top: headerHeight - 30, // Overlap sedikit ke atas
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF8F9FD),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))
                  ],
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Handle Bar (Garis kecil di tengah)
                      Center(
                        child: Container(
                          width: 40, height: 4,
                          decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Judul
                      const Text(
                        "Hasil Deteksi",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      const SizedBox(height: 20),

                      // KARTU WARNA UTAMA
                      if (_isLoading)
                        const Center(child: CircularProgressIndicator())
                      else if (_detectedColor != null)
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))
                            ],
                          ),
                          child: Row(
                            children: [
                              // Lingkaran Warna
                              Container(
                                width: 70, height: 70,
                                decoration: BoxDecoration(
                                  color: _detectedColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.grey.shade100, width: 4),
                                  boxShadow: [
                                    BoxShadow(color: _detectedColor!.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 4))
                                  ],
                                ),
                              ),
                              const SizedBox(width: 20),
                              
                              // Info Hex
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text("Warna Dominan", style: TextStyle(color: Colors.grey, fontSize: 12)),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          hexCode,
                                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1),
                                        ),
                                        const SizedBox(width: 8),
                                        GestureDetector(
                                          onTap: () => _copyToClipboard(hexCode),
                                          child: const Icon(Icons.copy, size: 18, color: Colors.blueAccent),
                                        )
                                      ],
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      
                      const SizedBox(height: 30),

                      // KOMPOSISI CAT (WIDGET REUSABLE)
                      if (_detectedColor != null)
                        ColorCompositionWidget(targetColor: _detectedColor!),
                      
                      const SizedBox(height: 100), // Spacer bawah agar tidak tertutup FAB
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),

      // ---------------------------------------------
      // 3. FLOATING ACTION BUTTON (TENGAH BAWAH)
      // ---------------------------------------------
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _pickImage(ImageSource.camera),
        backgroundColor: Colors.black, // Aksen hitam elegan
        elevation: 4,
        icon: const Icon(Icons.camera_alt_rounded, color: Colors.white),
        label: Text(
          _image == null ? "Mulai Deteksi" : "Foto Ulang", 
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}