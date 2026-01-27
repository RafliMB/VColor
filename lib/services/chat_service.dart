import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatService {
  // final String baseUrl = "http://localhost:5000/api/mobile/chat";
  // final String baseUrl = "https://parablastic-etiologically-shin.ngrok-free.dev/api/mobile/chat";
  final String baseUrl = "https://rafli101-vcolor.hf.space/api/mobile/chat";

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