import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../auth/domain/user_model.dart';
import '../domain/timetable_models.dart';

class TimetableService {
  final String baseUrl = 'http://127.0.0.1:8000/api';

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Token $token',
    };
  }

  Future<List<TimetableEntry>> getEntries({
    int? teacherId,
    String? department,
    String? section,
    String? semester,
  }) async {
    final headers = await _getHeaders();
    String url = '$baseUrl/timetable/entries/?';
    if (teacherId != null) url += 'teacher_id=$teacherId&';
    if (department != null && department.isNotEmpty) url += 'department=$department&';
    if (section != null && section.isNotEmpty) url += 'section=$section&';
    if (semester != null && semester.isNotEmpty) url += 'semester=$semester&';
    
    final response = await http.get(Uri.parse(url), headers: headers);
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => TimetableEntry.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load timetable entries');
    }
  }

  Future<List<User>> getTeachers() async {
    final headers = await _getHeaders();
    final response = await http.get(Uri.parse('$baseUrl/auth/teachers/'), headers: headers);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => User.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load teachers');
    }
  }

  Future<void> createEntry(Map<String, dynamic> data) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/timetable/entries/'),
      headers: headers,
      body: json.encode(data),
    );
    if (response.statusCode != 201) throw Exception('Failed to create entry');
  }

  Future<void> deleteEntry(int id) async {
     final headers = await _getHeaders();
     final response = await http.delete(Uri.parse('$baseUrl/timetable/entries/$id/'), headers: headers);
     if (response.statusCode != 204) throw Exception('Failed to delete entry');
  }
}
