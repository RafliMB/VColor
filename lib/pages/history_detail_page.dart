import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'dart:ui';

class HistoryDetailPage extends StatefulWidget {
  final Map<String, dynamic> historyData;

  const HistoryDetailPage({super.key, required this.historyData});

  @override
  State<HistoryDetailPage> createState() => _HistoryDetailPageState();
}

class _HistoryDetailPageState extends State<HistoryDetailPage> {
  late String currentImageUrl;
  late String originalImageUrl;
  late Color currentColor;
  late String colorName;

  bool isComparing = false;
  bool isProcessing = false;
  bool canRecolor = false;

  // Data Simulasi
  Map<String, String> paintInfo = {
    "code": "NP OW 1002 P",
    "product": "Nippon Weatherbond",
    "base": "Base A",
    "formula": "2x White, 1x Yellow Oxide",
  };

  // Pilihan warna untuk recolor
  final List<Color> colorOptions = [
    Colors.white,
    const Color(0xFFD32F2F),
    const Color(0xFF388E3C),
    const Color(0xFF1976D2),
    const Color(0xFFFBC02D),
    const Color(0xFF7B1FA2),
    const Color(0xFF8D6E63),
    const Color(0xFF212121),
    Colors.teal,
    Colors.orangeAccent,
  ];

  @override
  void initState() {
    super.initState();
    currentImageUrl = widget.historyData['image_url'] ?? '';
    originalImageUrl = widget.historyData['original_url'] ?? '';
    currentColor = Color(widget.historyData['color_value'] ?? 0xFFFFFFFF);
    colorName = widget.historyData['color_name'] ?? 'Warna Tanpa Nama';

    // Cek ketersediaan fitur recolor
    final maskId = widget.historyData['mask_id'];
    final sourceId = widget.historyData['source_id'];

    if (maskId != null &&
        maskId.toString().isNotEmpty &&
        sourceId != null &&
        sourceId.toString().isNotEmpty) {
      canRecolor = true;
    }

    _generatePaintInfo(currentColor);
  }

  void _generatePaintInfo(Color c) {
    int r = (c.r * 255).round();
    int g = (c.g * 255).round();
    int b = (c.b * 255).round();

    String code = "NP N-${(r + g + b) ~/ 3}";
    String base = "Base A";
    String formula = "Standar";

    // Logika sederhana simulasi kode cat
    if (r > g && r > b) {
      code = "NP R-${r ~/ 2} (Red)";
    } else if (g > r && g > b) {
      code = "NP G-${g ~/ 2} (Green)";
    } else if (b > r && b > g) {
      code = "NP B-${b ~/ 2} (Blue)";
    }

    double brightness = (r * 0.299 + g * 0.587 + b * 0.114);
    if (brightness > 200) {
      base = "Base A (Pastel)";
      formula = "Pigmen Ringan";
    } else if (brightness > 100) {
      base = "Base B (Medium)";
      formula = "Pigmen Sedang";
    } else {
      base = "Base D (Deep)";
      formula = "Pigmen Pekat";
    }

    setState(() {
      paintInfo = {
        "code": code,
        "product": "Nippon Weatherbond",
        "base": base,
        "formula": formula,
      };
    });
  }

  Future<void> _updateColor(Color color) async {
    if (!canRecolor || isProcessing) return;

    setState(() {
      isProcessing = true;
      currentColor = color; // Update UI langsung agar responsif
    });

    _generatePaintInfo(color); // Update info cat langsung

    try {
      String hexColor = '#${color.toARGB32().toRadixString(16).substring(2)}';

      final result = await ApiService().recolorImage(
        maskId: widget.historyData['mask_id'],
        sourceId: widget.historyData['source_id'],
        hexColor: hexColor,
      );

      if (!mounted) return;

      setState(() {
        currentImageUrl =
            result['result_url'] +
            "?t=${DateTime.now().millisecondsSinceEpoch}";
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal: $e")));
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkColor = currentColor.computeLuminance() < 0.5;
    // Kita naikkan sedikit tinggi header agar portrait lebih lega (misal 50% layar)
    final double headerHeight = MediaQuery.of(context).size.height * 0.50;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // --- 1. GAMBAR HEADER DENGAN BLURRED BACKGROUND ---
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: headerHeight,
            child: GestureDetector(
              onLongPressStart: (_) {
                if (originalImageUrl.isNotEmpty)
                  setState(() => isComparing = true);
              },
              onLongPressEnd: (_) => setState(() => isComparing = false),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // A. LAYER BACKGROUND (Buram & Gelap)
                  Image.network(
                    isComparing ? originalImageUrl : currentImageUrl,
                    fit: BoxFit.cover, // Memenuhi area
                  ),
                  // Efek Blur dan Gelap di atas background
                  Positioned.fill(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
                      child: Container(
                        color: Colors.black.withOpacity(
                          0.4,
                        ), // Overlay gelap agar konten di bawahnya terbaca
                      ),
                    ),
                  ),

                  // B. LAYER GAMBAR UTAMA (Utuh/Contain)
                  Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Image.network(
                        isComparing ? originalImageUrl : currentImageUrl,
                        key: ValueKey(isComparing ? "orig" : currentImageUrl),
                        fit:
                            BoxFit.contain, // Pastikan seluruh gambar terlihat!
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.broken_image, color: Colors.white),
                      ),
                    ),
                  ),

                  // Overlay Loading (Tetap di paling atas)
                  if (isProcessing)
                    Container(
                      color: Colors.black45,
                      child: const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    ),

                  // Indikator "Tahan untuk Bandingkan" (Tetap sama)
                  if (originalImageUrl.isNotEmpty && !isProcessing)
                    Positioned(
                      bottom:
                          16 +
                          30, // Naikkan sedikit agar tidak tertutup rounded sheet
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isComparing
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isComparing
                                  ? "Lepas untuk Hasil"
                                  : "Tahan: Original",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Tombol Back (Tetap sama)
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.black38, // Sedikit lebih gelap
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // --- 2. BOTTOM SHEET INFO (Draggable / Scrollable) ---
          Positioned.fill(
            top: headerHeight - 30, // Overlap sedikit
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 20,
                    offset: Offset(0, -5),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle Bar (Hiasan visual)
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Judul Project
                    Text(
                      colorName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      "Disimpan pada Riwayat Desain",
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),

                    const SizedBox(height: 30),

                    // KARTU SPESIFIKASI CAT (Paint Spec Card)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: currentColor, // Warna background sesuai cat
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: currentColor.withOpacity(0.4),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Icon Cat
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.format_paint_rounded,
                                  color: isDarkColor
                                      ? Colors.white
                                      : Colors.black54,
                                ),
                              ),
                              // Kode HEX
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isDarkColor
                                      ? Colors.white
                                      : Colors.black87,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  "#${currentColor.value.toRadixString(16).substring(2).toUpperCase()}",
                                  style: TextStyle(
                                    color: isDarkColor
                                        ? Colors.black87
                                        : Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Detail Info
                          Text(
                            paintInfo['product']!,
                            style: TextStyle(
                              color: isDarkColor
                                  ? Colors.white70
                                  : Colors.black54,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            paintInfo['code']!,
                            style: TextStyle(
                              color: isDarkColor
                                  ? Colors.white
                                  : Colors.black87,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Divider(
                            color: isDarkColor
                                ? Colors.white24
                                : Colors.black12,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildSpecItem(
                                "BASE",
                                paintInfo['base']!,
                                isDarkColor,
                              ),
                              _buildSpecItem(
                                "FORMULA",
                                paintInfo['formula']!,
                                isDarkColor,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // SECTION RECOLOR
                    if (canRecolor) ...[
                      const Text(
                        "Eksplorasi Warna Lain",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 60,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: colorOptions.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 16),
                          itemBuilder: (context, index) {
                            final color = colorOptions[index];
                            final isSelected =
                                currentColor.value == color.value;
                            return GestureDetector(
                              onTap: () => _updateColor(color),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: isSelected ? 60 : 50,
                                height: isSelected ? 60 : 50,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? Colors.black87
                                        : Colors.grey.shade200,
                                    width: isSelected ? 3 : 1,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: color.withOpacity(0.4),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ]
                                      : [],
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 24,
                                      )
                                    : null,
                              ),
                            );
                          },
                        ),
                      ),
                    ] else ...[
                      // Tampilan Legacy (Jika tidak bisa recolor)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.history_edu,
                              color: Colors.grey[400],
                              size: 30,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Arsip Lama",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Fitur ubah warna tidak tersedia untuk desain ini.",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 40), // Bottom padding
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecItem(String label, String value, bool isDarkBg) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isDarkBg ? Colors.white54 : Colors.black38,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: isDarkBg ? Colors.white : Colors.black87,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
