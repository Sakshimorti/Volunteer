import 'dart:convert';
import 'package:http/http.dart' as http;

class ImpactService {
  static const String baseUrl = 'http://localhost:8000'; // Update as needed

  static Future<Map<String, dynamic>> fetchImpact(String volunteerId) async {
    final url = Uri.parse('$baseUrl/volunteer/impact/$volunteerId');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to load impact data');
    }
  }
}
