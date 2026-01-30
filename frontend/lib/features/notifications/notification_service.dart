import 'dart:convert';
import 'package:http/http.dart' as http;

class NotificationService {
  static const String baseUrl = 'http://localhost:8000'; // Update as needed

  static Future<List<Map<String, dynamic>>> fetchNotifications(
    String volunteerId,
  ) async {
    final url = Uri.parse('$baseUrl/volunteer/notifications/$volunteerId');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load notifications');
    }
  }
}
