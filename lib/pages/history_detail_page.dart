import 'package:flutter/material.dart';
import '../services/api_service.dart';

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
  bool canRecolor = false; // Flag untuk mengecek apakah bisa direcolor

  // Data Simulasi Nippon Paint
  Map<String, String> paintInfo = {
    "code": "NP OW 1002 P",
    "product": "Nippon Weatherbond",
    "base": "Base A",
    "formula": "2x White, 1x Yellow Oxide"
  };

  final List<Color> colorOptions = [
    Colors.white, const Color(0xFFD32F2F), const Color(0xFF388E3C),
    const Color(0xFF1976D2), const Color(0xFFFBC02D), const Color(0xFF7B1FA2),
  ];

  @override
  void initState() {
    super.initState();
    currentImageUrl = widget.historyData['image_url'] ?? '';
    originalImageUrl = widget.historyData['original_url'] ?? '';
    currentColor = Color(widget.historyData['color_value'] ?? 0xFFFFFFFF);
    colorName = widget.historyData['color_name'] ?? 'Warna';

    // CEK DATA: Apakah riwayat ini punya ID untuk recolor?
    // Data lama biasanya mask_id atau source_id nya kosong
    final maskId = widget.historyData['mask_id'];
    final sourceId = widget.historyData['source_id'];
    
    if (maskId != null && maskId.toString().isNotEmpty && 
        sourceId != null && sourceId.toString().isNotEmpty) {
      canRecolor = true;
    } else {
      canRecolor = false;
    }

    _generatePaintInfo(currentColor);
  }

  void _generatePaintInfo(Color c) {
    int r = (c.r * 255).round();
    int g = (c.g * 255).round();
    int b = (c.b * 255).round();

    String productName = "Nippon Weatherbond";
    String base = "Base A";
    String code = "NP OW 1001";
    String formula = "";

    double brightness = (r * 0.299 + g * 0.587 + b * 0.114);

    if (brightness > 200) {
      base = "Base A (Putih)";
      formula = "Sedikit pigmen (Pastel)";
    } else if (brightness > 150) {
      base = "Base B";
      formula = "Campuran Medium";
    } else if (brightness > 80) {
      base = "Base C";
      formula = "Warna Dominan";
    } else {
      base = "Base D (Transparan)";
      formula = "Full Pigmen (Warna Pekat)";
    }

    if (r > g && r > b) {
      code = "NP R-$r (Red Series)"; 
    } else if (g > r && g > b) {
      code = "NP G-$g (Green Series)";
    } else if (b > r && b > g) {
      code = "NP B-$b (Blue Series)"; 
    } else {
      code = "NP N-${(r+g+b)~/3} (Neutral)"; 
    }

    setState(() {
      paintInfo = {
        "code": code,
        "product": productName,
        "base": base,
        "formula": formula
      };
    });
  }

  Future<void> _updateColor(Color color) async {
    // PENGAMAN: Jangan jalankan jika data tidak lengkap
    if (!canRecolor) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fitur ganti warna tidak tersedia untuk riwayat lama."))
      );
      return;
    }

    setState(() => isProcessing = true);
    try {
      String hexColor = '#${color.toARGB32().toRadixString(16).substring(2)}';
      
      final result = await ApiService().recolorImage(
        maskId: widget.historyData['mask_id'],
        sourceId: widget.historyData['source_id'],
        hexColor: hexColor,
      );

      if (!mounted) return;

      setState(() {
        currentImageUrl = result['result_url'] + "?t=${DateTime.now().millisecondsSinceEpoch}";
        currentColor = color;
        _generatePaintInfo(color);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal: $e")));
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detail & Komposisi")),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. AREA GAMBAR ---
            GestureDetector(
              onLongPressStart: (_) => setState(() => isComparing = true),
              onLongPressEnd: (_) => setState(() => isComparing = false),
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    height: 300,
                    width: double.infinity,
                    color: Colors.grey.shade200,
                    child: isProcessing 
                        ? const Center(child: CircularProgressIndicator())
                        : Image.network(
                            // Fallback jika original URL kosong (data lama)
                            isComparing && originalImageUrl.isNotEmpty 
                                ? originalImageUrl 
                                : currentImageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, _) => const Icon(Icons.broken_image),
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Chip(
                      label: Text(
                        isComparing 
                          ? (originalImageUrl.isNotEmpty ? "Original" : "Original Tidak Tersedia") 
                          : "Hasil Visualisasi"
                      ),
                      backgroundColor: Colors.black54,
                      labelStyle: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(
                    originalImageUrl.isNotEmpty 
                      ? "Tekan & Tahan gambar untuk membandingkan" 
                      : "Gambar original tidak tersedia untuk riwayat ini", 
                    style: const TextStyle(color: Colors.grey, fontSize: 12)
                  ),
                  const SizedBox(height: 20),

                  // --- 2. KOMPOSISI CAT ---
                  const Text("Komposisi Warna", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.1), 
                          blurRadius: 10
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50, height: 50,
                          decoration: BoxDecoration(
                            color: currentColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.grey.shade300)
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(paintInfo['code']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text(paintInfo['product']!, style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                              const Divider(),
                              Text("Base: ${paintInfo['base']}", style: const TextStyle(fontSize: 12)),
                              Text("Formula: ${paintInfo['formula']}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                        const Icon(Icons.format_paint, color: Colors.green, size: 30),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // --- 3. UBAH WARNA (HANYA JIKA DATA LENGKAP) ---
                  if (canRecolor) ...[
                    const Text("Coba Warna Lain", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 60,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: colorOptions.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () => _updateColor(colorOptions[index]),
                            child: CircleAvatar(
                              backgroundColor: colorOptions[index],
                              radius: 24,
                              child: currentColor == colorOptions[index] 
                                  ? const Icon(Icons.check, color: Colors.white) 
                                  : null,
                            ),
                          );
                        },
                      ),
                    ),
                  ] else ...[
                    // TAMPILAN JIKA TIDAK BISA RECOLOR
                    Container(
                      padding: const EdgeInsets.all(12),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.orange.shade700),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              "Fitur ubah warna tidak tersedia untuk riwayat lama. Silakan buat desain baru.",
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}