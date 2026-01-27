import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:vcolor_app/services/api_service.dart';

class ColorDetectorPage extends StatefulWidget {
  const ColorDetectorPage({super.key});

  @override
  State<ColorDetectorPage> createState() => _ColorDetectorPageState();
}

class _ColorDetectorPageState extends State<ColorDetectorPage> {
  File? _image;
  Color? _detectedColor;
  Map<String, dynamic>? _composition;
  bool _isLoading = false;
  final ApiService _apiService = ApiService();

  // 1. Ambil Gambar dari Kamera
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _composition = null; // Reset hasil lama
      });
      _extractColor();
    }
  }

  // 2. Ekstrak Warna Dominan dari Foto
  Future<void> _extractColor() async {
    if (_image == null) return;

    setState(() => _isLoading = true);
    
    // Gunakan PaletteGenerator untuk cari warna dominan
    final PaletteGenerator generator = await PaletteGenerator.fromImageProvider(
      FileImage(_image!),
      size: const Size(200, 200), // Resize biar cepat
    );

    // Ambil warna yang paling mencolok (Dominant / Vibrant)
    Color color = generator.dominantColor?.color ?? 
                  generator.vibrantColor?.color ?? 
                  Colors.white;

    setState(() {
      _detectedColor = color;
    });

    // 3. Kirim ke Backend untuk hitung resep cat
    await _getComposition(color);
  }

  Future<void> _getComposition(Color color) async {
    try {
      final result = await _apiService.getColorComposition(
        color.red,
        color.green,
        color.blue,
      );

      setState(() {
        _composition = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal menghitung komposisi: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Deteksi Campuran Warna")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Area Gambar
            Container(
              height: 300,
              width: double.infinity,
              color: Colors.grey[200],
              child: _image != null
                  ? Image.file(_image!, fit: BoxFit.cover)
                  : const Center(child: Icon(Icons.camera_alt, size: 50, color: Colors.grey)),
            ),

            const SizedBox(height: 20),

            // Tombol Ambil Foto
            ElevatedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.camera),
              label: const Text("Ambil Foto Warna"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
            ),

            const SizedBox(height: 30),

            // Hasil Deteksi
            if (_isLoading)
              const CircularProgressIndicator()
            else if (_detectedColor != null && _composition != null)
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    // Kotak Warna yang Terdeteksi
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black12)],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: _detectedColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.grey),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Warna Terdeteksi",
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              Text("RGB: ${_detectedColor!.red}, ${_detectedColor!.green}, ${_detectedColor!.blue}"),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Bar Komposisi Cat
                    const Text(
                      "Estimasi Campuran Cat:",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    _buildCompositionBar("Putih (Base)", _composition!['putih'], Colors.grey[200]!, Colors.black),
                    _buildCompositionBar("Merah", _composition!['merah'], Colors.red, Colors.white),
                    _buildCompositionBar("Kuning", _composition!['kuning'], Colors.yellow, Colors.black),
                    _buildCompositionBar("Biru", _composition!['biru'], Colors.blue, Colors.white),
                    _buildCompositionBar("Hitam", _composition!['hitam'], Colors.black, Colors.white),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompositionBar(String label, dynamic percentage, Color barColor, Color textColor) {
    // Validasi tipe data (kadang bisa int atau double)
    double value = (percentage is int) ? percentage.toDouble() : (percentage as double);
    
    if (value <= 0) return const SizedBox.shrink(); // Sembunyikan jika 0%

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$label: $value%"),
          const SizedBox(height: 5),
          Stack(
            children: [
              Container(height: 15, width: double.infinity, color: Colors.grey[300]), // Background
              Container(
                height: 15,
                width: MediaQuery.of(context).size.width * (value / 100),
                color: barColor,
              ),
            ],
          )
        ],
      ),
    );
  }
}