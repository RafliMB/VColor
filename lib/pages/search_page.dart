import 'package:flutter/material.dart';

class SearchResultScreen extends StatefulWidget {
  const SearchResultScreen({super.key});

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen> {
  final List<Map<String, dynamic>> _allColors = [
    {'name': 'Lemon Yellow', 'color': const Color(0xFFFFF700)},
    {'name': 'Light Yellow', 'color': const Color(0xFFFFFFA5)},
    {'name': 'Dark Yellow', 'color': const Color(0xFFE6B822)},
    {'name': 'Gold Yellow', 'color': const Color(0xFFFFD700)},
    {'name': 'Sky Blue', 'color': const Color(0xFF87CEEB)},
    {'name': 'Navy Blue', 'color': const Color(0xFF000080)},
    {'name': 'Soft Red', 'color': const Color(0xFFFF6B6B)},
    {'name': 'Dark Red', 'color': const Color(0xFF8B0000)},
    {'name': 'Mint Green', 'color': const Color(0xFF98FF98)},
  ];

  List<Map<String, dynamic>> _foundColors = [];

  final TextEditingController _searchController = TextEditingController();
  bool _isInit = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final dynamic args = ModalRoute.of(context)!.settings.arguments;
      if (args != null && args is String) {
        _searchController.text = args;
        _runFilter(args);
      } else {
        _foundColors = _allColors;
      }
      _isInit = false;
    }
  }

  void _runFilter(String enteredKeyword) {
    List<Map<String, dynamic>> results = [];
    if (enteredKeyword.isEmpty) {
      results = _allColors;
    } else {
      results = _allColors
          .where(
            (item) => item["name"].toLowerCase().contains(
              enteredKeyword.toLowerCase(),
            ),
          )
          .toList();
    }

    setState(() {
      _foundColors = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pushNamed(context, '/main'),
        ),
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => _runFilter(value),
            decoration: const InputDecoration(
              hintText: "Cari warna...",
              prefixIcon: Icon(Icons.search),
              border: InputBorder.none,
              contentPadding: EdgeInsets.only(top: 8),
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0, left: 8.0),
              child: Text(
                "Ditemukan ${_foundColors.length} warna",
                style: const TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            Expanded(
              child: _foundColors.isEmpty
                  ? const Center(child: Text('Warna tidak ditemukan'))
                  : GridView.builder(
                      itemCount: _foundColors.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.85,
                          ),
                      itemBuilder: (context, index) {
                        final colorItem = _foundColors[index];
                        return _buildColorCard(
                          context,
                          colorItem['name'],
                          colorItem['color'],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorCard(BuildContext context, String name, Color color) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          '/detail',
          arguments: {'name': name, 'color': color},
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Center(
                child: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
