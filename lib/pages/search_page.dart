import 'package:flutter/material.dart';

class SearchResultScreen extends StatelessWidget {
  const SearchResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)),
        title: Container(
          height: 40, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: const TextField(decoration: InputDecoration(hintText: "Kuning", prefixIcon: Icon(Icons.search), border: InputBorder.none, contentPadding: EdgeInsets.only(top: 4))),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.85,
          children: [
            _buildColorCard(context, "Lemon Yellow", const Color(0xFFFFF700)),
            _buildColorCard(context, "Light Yellow", const Color(0xFFFFFFA5)),
            _buildColorCard(context, "Dark Yellow", const Color(0xFFE6B822)),
            _buildColorCard(context, "Gold Yellow", const Color(0xFFFFD700)),
          ],
        ),
      ),
    );
  }

  Widget _buildColorCard(BuildContext context, String name, Color color) {
    return GestureDetector(
      onTap: () {
        // Navigasi ke Detail dengan membawa Data (Arguments)
        Navigator.pushNamed(
          context, 
          '/detail', 
          arguments: {'name': name, 'color': color}
        );
      },
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
            Expanded(flex: 3, child: Container(decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20))))),
            Expanded(flex: 1, child: Center(child: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)))),
          ],
        ),
      ),
    );
  }
}