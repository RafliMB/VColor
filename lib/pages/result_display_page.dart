import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';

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

  final List<Color> colorOptions = [
    Colors.white,
    Colors.red,
    Colors.pink,
    Colors.purple,
    Colors.deepPurple,
    Colors.indigo,
    Colors.blue,
    Colors.lightBlue,
    Colors.cyan,
    Colors.teal,
    Colors.green,
    Colors.lightGreen,
    Colors.lime,
    Colors.yellow,
    Colors.amber,
    Colors.orange,
    Colors.deepOrange,
    Colors.brown,
    Colors.grey,
    Colors.blueGrey,
  ];

  @override
  void initState() {
    super.initState();
    currentImageUrl = widget.imageUrl;
  }

  Future<void> _updateColor(Color color) async {
    setState(() {
      isProcessing = true;
      selectedColor = color;
    });

    try {
      // PERBAIKAN 1: Gunakan toARGB32() menggantikan .value
      String hexColor = '#${color.toARGB32().toRadixString(16).substring(2)}';

      final result = await ApiService().recolorImage(
        maskId: widget.maskId,
        sourceId: widget.sourceId,
        hexColor: hexColor,
      );

      // PERBAIKAN 2: Cek mounted sebelum setState
      if (!mounted) return;

      setState(() {
        currentImageUrl = result['result_url'];
        currentImageUrl += "?t=${DateTime.now().millisecondsSinceEpoch}";
      });
    } catch (e) {
      // PERBAIKAN 2: Cek mounted sebelum pakai context di SnackBar
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal: $e")));
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  Future<void> _showSaveDialog() async {
    final TextEditingController nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Simpan Desain"),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            hintText: "Beri nama ruangan (misal: Ruang Tamu)",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _saveToFirestore(nameController.text.trim());
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  Future<void> _saveToFirestore(String name) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String finalName = name.isEmpty
        ? "Desain ${DateTime.now().hour}:${DateTime.now().minute}"
        : name;

    setState(() => isProcessing = true);

    try {
      await DatabaseService(uid: user.uid).saveScanHistory(
        imageUrl: currentImageUrl,
        originalUrl: widget.originalUrl,
        maskId: widget.maskId,
        sourceId: widget.sourceId,
        colorName: finalName,
        // PERBAIKAN 1: Gunakan toARGB32()
        colorValue: selectedColor.toARGB32(),
      );

      // PERBAIKAN 2: Cek mounted sebelum navigasi/snackbar
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Berhasil disimpan ke Riwayat!")),
      );

      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal menyimpan: $e")));
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Hasil Desain"),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: Colors.blue, size: 30),
            onPressed: isProcessing ? null : _showSaveDialog,
            tooltip: "Simpan ke Riwayat",
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: Colors.black12,
              child: Center(
                child: isProcessing
                    ? const CircularProgressIndicator()
                    : Image.network(
                        currentImageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.error,
                              color: Colors.red,
                              size: 40,
                            ),
                      ),
              ),
            ),
          ),
          Container(
            height: 120,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 8.0, bottom: 8.0),
                  child: Text(
                    "Pilih Warna Cat:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: colorOptions.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final color = colorOptions[index];
                      // PERBAIKAN 1: Gunakan toARGB32() untuk perbandingan
                      final isSelected =
                          selectedColor.toARGB32() == color.toARGB32();
                      return GestureDetector(
                        onTap: () => _updateColor(color),
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? Colors.blue
                                  : Colors.grey.shade300,
                              width: isSelected ? 3 : 1,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 20,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
