import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import '../services/storage_service.dart';

class ResultDisplayPage extends StatefulWidget {
  final String imageUrl;
  final String originalUrl;
  final String maskId;
  final String sourceId;

  const ResultDisplayPage({
    super.key,
    required this.imageUrl,
    required this.originalUrl,
    required this.maskId,
    required this.sourceId,
  });

  @override
  State<ResultDisplayPage> createState() => _ResultDisplayPageState();
}

class _ResultDisplayPageState extends State<ResultDisplayPage> {
  late String currentImageUrl;
  bool isProcessing = false;
  Color selectedColor = Colors.white;
  Color pickerColor = Colors.white; // Variabel sementara untuk color picker

  late ScaffoldMessengerState _scaffoldMessenger;

  // Daftar warna statis (Preset)
  final List<Color> colorOptions = [
    Colors.white, const Color(0xFFF5F5DC), // Beige
    Colors.grey, Colors.blueGrey,
    const Color(0xFF8D6E63), // Brown
    const Color(0xFF212121), // Dark Grey
    Colors.redAccent, Colors.pinkAccent,
    Colors.deepPurpleAccent, Colors.indigoAccent,
    Colors.blueAccent, Colors.lightBlueAccent,
    Colors.teal, Colors.green,
    Colors.lightGreen, Colors.lime,
    Colors.amber, Colors.orangeAccent,
  ];

  @override
  void initState() {
    super.initState();
    currentImageUrl = widget.imageUrl;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scaffoldMessenger = ScaffoldMessenger.of(context);
  }

  @override
  void dispose() {
    _scaffoldMessenger.hideCurrentSnackBar();
    super.dispose();
  }

  // --- FUNGSI UPDATE WARNA (API) ---
  Future<void> _updateColor(Color color) async {
    if (isProcessing) return;

    setState(() {
      isProcessing = true;
      selectedColor = color;
    });

    try {
      // Pastikan HEX color selalu valid 6 digit
      String hexColor = '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';

      final result = await ApiService().recolorImage(
        maskId: widget.maskId,
        sourceId: widget.sourceId,
        hexColor: hexColor,
      );

      if (!mounted) return;

      setState(() {
        currentImageUrl = result['result_url'];
        // Trick bypass cache
        currentImageUrl += "?t=${DateTime.now().millisecondsSinceEpoch}";
      });
    } catch (e) {
      if (!mounted) return;
      _scaffoldMessenger.showSnackBar(SnackBar(
        content: Text("Gagal mengubah warna: $e"),
        backgroundColor: Colors.red,
      ));
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  // --- FUNGSI COLOR PICKER DIALOG ---
  void _showColorPickerDialog() {
    pickerColor = selectedColor; // Set warna awal picker sesuai yg aktif
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pilih Warna Bebas'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: pickerColor,
            onColorChanged: (color) {
              setState(() => pickerColor = color);
            },
            showLabel: true, // Tampilkan kode HEX
            pickerAreaHeightPercent: 0.8,
            enableAlpha: false, // Dinding tidak butuh transparan
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Batal'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          ElevatedButton(
            child: const Text('Pilih'),
            onPressed: () {
              Navigator.of(context).pop();
              _updateColor(pickerColor); // Terapkan warna hasil picker
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showSaveDialog() async {
    final TextEditingController nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Simpan Hasil Desain"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Beri nama untuk menyimpan ke riwayat desainmu."),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: "Contoh: Ruang Tamu Baru",
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _saveToFirestore(nameController.text.trim());
            },
            child: const Text("Simpan", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _saveToFirestore(String name) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text("Silakan login untuk menyimpan.")),
      );
      return;
    }

    String finalName = name.isEmpty
        ? "Desain ${DateTime.now().hour}:${DateTime.now().minute}"
        : name;

    setState(() => isProcessing = true);

    try {
      String finalImageUrl = currentImageUrl;

      // Cek apakah URL masih dari server sementara (bukan Cloudinary)
      if (!currentImageUrl.contains("cloudinary.com")) {
        String? permanentUrl = await StorageService().uploadImageFromUrl(
          currentImageUrl, 
          "history_visualizations"
        );

        if (permanentUrl != null) {
          finalImageUrl = permanentUrl;
        } else {
          throw Exception("Gagal upload ke Cloudinary");
        }
      }

      await DatabaseService(uid: user.uid).saveScanHistory(
        imageUrl: finalImageUrl,
        originalUrl: widget.originalUrl,
        maskId: widget.maskId,
        sourceId: widget.sourceId,
        colorName: finalName,
        colorValue: selectedColor.value,
      );

      if (!mounted) return;

      _scaffoldMessenger.showSnackBar(
        SnackBar(
          content: const Text("Desain berhasil disimpan permanen!"),
          backgroundColor: Colors.green,
          action: SnackBarAction(
            label: "LIHAT",
            textColor: Colors.white,
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _scaffoldMessenger.showSnackBar(
        SnackBar(content: Text("Gagal menyimpan: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. AREA GAMBAR UTAMA
          Positioned.fill(
            child: InteractiveViewer(
              maxScale: 4.0,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  child: Image.network(
                    currentImageUrl,
                    key: ValueKey(currentImageUrl),
                    fit: BoxFit.contain,
                    width: double.infinity,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white24),
                      );
                    },
                    errorBuilder: (_, __, ___) => const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.broken_image_outlined, color: Colors.white54, size: 50),
                        SizedBox(height: 8),
                        Text("Gagal memuat gambar", style: TextStyle(color: Colors.white54)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 2. LOADING OVERLAY
          if (isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text("Menerapkan Warna...", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),

          // 3. HEADER OVERLAY
          Positioned(
            top: 0, left: 0, right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildGlassButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    _buildGlassButton(
                      icon: Icons.check_rounded,
                      label: "SIMPAN",
                      isPrimary: true,
                      onTap: isProcessing ? null : _showSaveDialog,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 4. FLOATING PALETTE (Updated with Color Picker)
          Positioned(
            bottom: 30, left: 20, right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Pilih Warna Cat",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 50,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      // Tambah 1 item untuk tombol Custom Color Picker
                      itemCount: colorOptions.length + 1,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        
                        // ITEM PERTAMA: TOMBOL CUSTOM COLOR PICKER
                        if (index == 0) {
                          return GestureDetector(
                            onTap: _showColorPickerDialog,
                            child: Container(
                              width: 50, height: 50,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const SweepGradient(
                                  colors: [
                                    Colors.red, Colors.yellow, Colors.green, Colors.blue, Colors.purple, Colors.red
                                  ],
                                ),
                                border: Border.all(color: Colors.grey.shade300, width: 2),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, spreadRadius: 1)
                                ],
                              ),
                              child: const Icon(Icons.colorize, color: Colors.white, size: 24),
                            ),
                          );
                        }

                        // ITEM LAINNYA: PRESET WARNA
                        final color = colorOptions[index - 1]; // Shift index karena ada tombol custom
                        final isSelected = selectedColor.toARGB32() == color.toARGB32();
                        
                        return GestureDetector(
                          onTap: () => _updateColor(color),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: isSelected ? 50 : 40,
                            height: isSelected ? 50 : 40,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? Colors.black : Colors.grey.shade300,
                                width: isSelected ? 3 : 1,
                              ),
                              boxShadow: isSelected ? [
                                BoxShadow(color: color.withOpacity(0.4), blurRadius: 8, spreadRadius: 2)
                              ] : [],
                            ),
                            child: isSelected
                                ? const Icon(Icons.check, color: Colors.white, size: 20)
                                : null,
                          ),
                        );
                      },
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

  Widget _buildGlassButton({
    required IconData icon,
    String? label,
    bool isPrimary = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: label != null ? 20 : 12, vertical: 12),
        decoration: BoxDecoration(
          color: isPrimary ? Colors.white : Colors.black45,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(
              icon, 
              color: isPrimary ? Colors.black : Colors.white, 
              size: 20
            ),
            if (label != null) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: isPrimary ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}