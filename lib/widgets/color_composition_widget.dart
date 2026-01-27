import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ColorCompositionWidget extends StatefulWidget {
  final Color targetColor;

  const ColorCompositionWidget({Key? key, required this.targetColor}) : super(key: key);

  @override
  State<ColorCompositionWidget> createState() => _ColorCompositionWidgetState();
}

class _ColorCompositionWidgetState extends State<ColorCompositionWidget> {
  Map<String, dynamic>? _composition;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  @override
  void didUpdateWidget(covariant ColorCompositionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetColor != widget.targetColor) {
      _fetchData();
    }
  }

  Future<void> _fetchData() async {
    // Cegah setState jika widget sudah tidak ada di pohon widget
    if (!mounted) return;
    
    setState(() => _isLoading = true);
    
    try {
      final result = await ApiService().getColorComposition(
        widget.targetColor.red,
        widget.targetColor.green,
        widget.targetColor.blue,
      );
      
      if (mounted) {
        setState(() {
          _composition = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(8.0),
        child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
      ));
    }

    // Jika gagal load / kosong
    if (_composition == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Komposisi Campuran Cat",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        
        // Gunakan SingleChildScrollView agar tidak overflow di layar kecil
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start, // Rata kiri agar rapi
            children: [
              _buildItem("Putih", _composition!['putih'], Colors.grey.shade200, Colors.black),
              const SizedBox(width: 10),
              _buildItem("Merah", _composition!['merah'], Colors.red.shade100, Colors.red),
              const SizedBox(width: 10),
              _buildItem("Kuning", _composition!['kuning'], Colors.yellow.shade100, Colors.orange),
              const SizedBox(width: 10),
              _buildItem("Biru", _composition!['biru'], Colors.blue.shade100, Colors.blue), // ✅ FITUR BARU
              const SizedBox(width: 10),
              _buildItem("Hitam", _composition!['hitam'], Colors.grey.shade800, Colors.white),
            ],
          ),
        ),
      ],
    );
  }

  // Helper untuk menampilkan kotak persentase
  Widget _buildItem(String label, dynamic rawPercent, Color boxColor, Color textColor) {
    // ✅ VALIDASI TIPE DATA (Agar tidak error saat menerima desimal)
    num percent = 0;
    if (rawPercent is int) percent = rawPercent;
    if (rawPercent is double) percent = rawPercent;

    // Sembunyikan jika 0% agar tampilan bersih
    if (percent <= 0) return const SizedBox();

    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: boxColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))
            ],
          ),
          child: Text(
            "$percent%",
            style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 14),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}