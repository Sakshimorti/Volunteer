import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'http://localhost:8000'; // Update with your backend URL

  static Future<bool> saveVolunteerProfile({
    required String name,
    required String email,
    required List<String> skills,
    required String availabilityStart,
    required String availabilityEnd,
    required String location,
  }) async {
    final url = Uri.parse('$baseUrl/volunteer/profile');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'skills': skills,
        'availability': [
          {'day': 'Any', 'start': availabilityStart, 'end': availabilityEnd},
        ],
        'lat': 0.0, // TODO: parse from location
        'lng': 0.0, // TODO: parse from location
      }),
    );
    return response.statusCode == 200;
  }
}
