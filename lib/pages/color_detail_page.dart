import 'package:flutter/material.dart';
import '../constants.dart';

class ColorDetailScreen extends StatelessWidget {
  const ColorDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // MENERIMA DATA DARI ARGUMENTS
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final String colorName = args['name'];
    final Color color = args['color'];

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.4, width: double.infinity, color: color,
            child: SafeArea(child: Align(alignment: Alignment.topLeft, child: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)))),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(24.0), color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(colorName, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text("NP AC 2050 A", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 12),
                  Row(children: const [Icon(Icons.favorite_border), SizedBox(width: 8), Text("Tambahkan ke Favorit")]),
                  const SizedBox(height: 24),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text("#FFFOOC", style: TextStyle(fontWeight: FontWeight.bold)),
                    const Text("Gloss", style: TextStyle(fontWeight: FontWeight.bold)),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(20)), child: const Text("Copy"))
                  ]),
                  const Divider(height: 40),
                  const Text("Tersedia dalam", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  _buildCheckItem("Vinilex 5000", true), _buildCheckItem("Spot-less Plus", true), _buildCheckItem("Weatherbond", false),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity, height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.darkButton, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                      onPressed: () {
                        Navigator.pushNamed(context, '/visualization');
                      },
                      child: const Text("Visualisasikan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
  Widget _buildCheckItem(String text, bool isAvailable) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 4.0), child: Row(children: [Icon(isAvailable ? Icons.check : Icons.close, size: 20, color: Colors.black), const SizedBox(width: 10), Text(text, style: const TextStyle(fontSize: 15))]));
  }
}