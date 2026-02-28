import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/classroom_models.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ClassroomService {
  final String baseUrl = 'http://127.0.0.1:8000/api/classroom';

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Token $token',
    };
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // ─── Subjects ─────────────────────────────────────────────────────────────

  Future<List<Subject>> getSubjects() async {
    final headers = await _getHeaders();
    final response = await http.get(Uri.parse('$baseUrl/subjects/'), headers: headers);
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => Subject.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load subjects');
    }
  }

  Future<Subject> createSubject(String name, String description) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/subjects/'),
      headers: headers,
      body: json.encode({'name': name, 'description': description}),
    );
    if (response.statusCode == 201) {
      return Subject.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create subject');
    }
  }

  Future<void> joinSubject(String code) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/subjects/join/'),
      headers: headers,
      body: json.encode({'code': code}),
    );
    if (response.statusCode != 200) throw Exception(json.decode(response.body)['error'] ?? 'Failed to join subject');
  }

  Future<void> deleteSubject(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(Uri.parse('$baseUrl/subjects/$id/'), headers: headers);
    if (response.statusCode != 204) throw Exception('Failed to delete subject');
  }

  Future<void> leaveSubject(int id) async {
     final headers = await _getHeaders();
     final response = await http.post(
       Uri.parse('$baseUrl/subjects/$id/leave/'),
       headers: headers,
     );
     if (response.statusCode != 200) throw Exception(json.decode(response.body)['error'] ?? 'Failed to leave subject');
  }

  // ─── Posts ────────────────────────────────────────────────────────────────

  Future<List<Post>> getPosts() async {
    final headers = await _getHeaders();
    final response = await http.get(Uri.parse('$baseUrl/posts/'), headers: headers);
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => Post.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load posts');
    }
  }

  Future<void> createPost(int subjectId, String content, PlatformFile? file) async {
    final token = await _getToken();
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/posts/'));
    request.headers['Authorization'] = 'Token $token';
    request.fields['subject'] = subjectId.toString();
    request.fields['content'] = content;
    
    if (file != null) {
      if (kIsWeb) {
        if (file.bytes != null) {
            request.files.add(http.MultipartFile.fromBytes(
            'file',
            file.bytes!,
            filename: file.name,
            ));
        }
      } else {
        if (file.path != null) {
             request.files.add(await http.MultipartFile.fromPath('file', file.path!));
        }
      }
    }

    final response = await request.send();
    if (response.statusCode != 201) throw Exception('Failed to create post');
  }

  // ─── Assignments ──────────────────────────────────────────────────────────

  Future<List<Assignment>> getAssignments(int subjectId) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/assignments/?subject=$subjectId'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => Assignment.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load assignments');
    }
  }

  Future<Assignment> createAssignment({
    required int subjectId,
    required String title,
    required String description,
    required String dueDate,   // YYYY-MM-DD
    required String dueTime,   // HH:MM:SS
  }) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/assignments/'),
      headers: headers,
      body: json.encode({
        'subject': subjectId,
        'title': title,
        'description': description,
        'due_date': dueDate,
        'due_time': dueTime,
      }),
    );
    if (response.statusCode == 201) {
      return Assignment.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create assignment: ${response.body}');
    }
  }

  Future<void> deleteAssignment(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/assignments/$id/'),
      headers: headers,
    );
    if (response.statusCode != 204) throw Exception('Failed to delete assignment');
  }

  // ─── Submissions ──────────────────────────────────────────────────────────

  Future<AssignmentSubmission> submitAssignment({
    required int assignmentId,
    required PlatformFile pdfFile,
    String notes = '',
  }) async {
    final token = await _getToken();
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/submissions/'));
    request.headers['Authorization'] = 'Token $token';
    request.fields['assignment'] = assignmentId.toString();
    request.fields['notes'] = notes;

    if (kIsWeb) {
      if (pdfFile.bytes != null) {
        request.files.add(http.MultipartFile.fromBytes(
          'pdf_file',
          pdfFile.bytes!,
          filename: pdfFile.name,
        ));
      }
    } else {
      if (pdfFile.path != null) {
        request.files.add(await http.MultipartFile.fromPath('pdf_file', pdfFile.path!));
      }
    }

    final streamedResponse = await request.send();
    final responseBody = await streamedResponse.stream.bytesToString();
    if (streamedResponse.statusCode == 201) {
      return AssignmentSubmission.fromJson(json.decode(responseBody));
    } else {
      throw Exception('Failed to submit assignment: $responseBody');
    }
  }

  Future<List<AssignmentSubmission>> getSubmissionsForAssignment(int assignmentId) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/assignments/$assignmentId/submissions/'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => AssignmentSubmission.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load submissions');
    }
  }
}
