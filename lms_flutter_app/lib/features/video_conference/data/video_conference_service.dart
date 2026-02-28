import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/video_conference_model.dart';

class VideoConferenceService {
  final String baseUrl = 'http://127.0.0.1:8000/api/video-conference/conferences';

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Token $token',
    };
  }

  Future<List<VideoConference>> getConferences() async {
    final headers = await _getHeaders();
    final response = await http.get(Uri.parse('$baseUrl/'), headers: headers);
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => VideoConference.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load conferences');
    }
  }

  Future<VideoConference> createConference(int subjectId, String title) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/'),
      headers: headers,
      body: json.encode({
        'subject': subjectId,
        'title': title,
      }),
    );
    
    if (response.statusCode == 201) {
      return VideoConference.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create conference');
    }
  }

  Future<void> endConference(int id) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/$id/end/'),
      headers: headers,
    );
    
    if (response.statusCode != 200) {
      throw Exception('Failed to end conference');
    }
  }
}
