import 'dart:convert';
import 'package:http/http.dart' as http;

class TaskService {
  static const String baseUrl = 'http://localhost:8000'; // Update as needed

  static Future<List<Map<String, dynamic>>> fetchTasks(
    String volunteerId,
  ) async {
    final url = Uri.parse('$baseUrl/volunteer/impact/$volunteerId');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['history'] as List).cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load tasks');
    }
  }

  static Future<bool> completeTask(String requestId, String volunteerId) async {
    final url = Uri.parse('$baseUrl/task/complete');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'request_id': requestId,
        'volunteer_id': volunteerId,
        'status': 'completed',
      }),
    );
    return response.statusCode == 200;
  }
}
