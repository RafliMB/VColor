import 'package:flutter/material.dart';

class FavoriteColorsScreen extends StatelessWidget {
  const FavoriteColorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)), title: const Text("Warna Favorit", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)), centerTitle: false),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: GridView.count(
          crossAxisCount: 2, crossAxisSpacing: 20, mainAxisSpacing: 20, childAspectRatio: 0.8,
          children: [
            _buildFavCard("Lemon Yellow", const Color(0xFFFFFF00)),
            _buildFavCard("Dark Yellow", const Color(0xFFE6B822)),
          ],
        ),
      ),
    );
  }

  Widget _buildFavCard(String name, Color color) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Expanded(flex: 3, child: Stack(children: [Container(decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)))), const Positioned(top: 10, right: 10, child: Icon(Icons.favorite, color: Colors.red, size: 24))])),
          Expanded(flex: 1, child: Center(child: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)))),
        ],
      ),
    );
  }
}