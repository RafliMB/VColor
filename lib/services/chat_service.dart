import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatService {
  final String baseUrl = "http://10.233.82.178:5000/api/chat"; 

  Future<String> sendMessage(String message) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({"message": message}), 
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['reply'] ?? "Maaf, saya tidak mengerti."; 
      } else {
        return "Error server: ${response.statusCode} - Cek log Flask.";
      }
    } catch (e) {
      return "Gagal terhubung: $e";
    }
  }
}