import 'dart:convert';
import 'package:http/http.dart' as http;

class OpportunityService {
  static Future<bool> acceptTask(String requestId, String volunteerId) async {
    final url = Uri.parse('$baseUrl/task/accept');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'request_id': requestId,
        'volunteer_id': volunteerId,
        'status': 'accepted',
      }),
    );
    return response.statusCode == 200;
  }

  static const String baseUrl = 'http://localhost:8000'; // Update as needed

  static Future<List<Map<String, dynamic>>> fetchNearbyOpportunities(
    String userId,
  ) async {
    final url = Uri.parse('$baseUrl/volunteer/requests/nearby/$userId');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load opportunities');
    }
  }
}
