import 'package:flutter/material.dart';
import '../data/classroom_service.dart';
import '../domain/classroom_models.dart';
import 'package:file_picker/file_picker.dart';

class ClassroomProvider with ChangeNotifier {
  final ClassroomService _service = ClassroomService();

  List<Subject> _subjects = [];
  List<Post> _posts = [];
  List<Assignment> _assignments = [];
  List<AssignmentSubmission> _teacherSubmissions = [];

  bool _isLoading = false;
  bool _isAssignmentLoading = false;

  List<Subject> get subjects => _subjects;
  List<Post> get posts => _posts;
  List<Assignment> get assignments => _assignments;
  List<AssignmentSubmission> get teacherSubmissions => _teacherSubmissions;
  bool get isLoading => _isLoading;
  bool get isAssignmentLoading => _isAssignmentLoading;

  // ─── Subjects ─────────────────────────────────────────────────────────────

  Future<void> fetchSubjects() async {
    _isLoading = true;
    notifyListeners();
    try {
      _subjects = await _service.getSubjects();
    } catch (e) {
      print(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Subject?> createSubject(String name, String description) async {
    try {
      final subject = await _service.createSubject(name, description);
      await fetchSubjects();
      return subject;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<void> joinSubject(String code) async {
    await _service.joinSubject(code);
    await fetchSubjects();
  }

  Future<void> deleteSubject(int id) async {
    await _service.deleteSubject(id);
    await fetchSubjects();
  }

  Future<void> leaveSubject(int id) async {
    await _service.leaveSubject(id);
    await fetchSubjects();
  }

  // ─── Posts ────────────────────────────────────────────────────────────────

  Future<void> fetchPosts() async {
    _isLoading = true;
    notifyListeners();
    try {
      _posts = await _service.getPosts();
    } catch (e) {
      print(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createPost(int subjectId, String content, PlatformFile? file) async {
    await _service.createPost(subjectId, content, file);
    await fetchPosts();
  }

  // ─── Assignments ──────────────────────────────────────────────────────────

  Future<void> fetchAssignments(int subjectId) async {
    _isAssignmentLoading = true;
    notifyListeners();
    try {
      _assignments = await _service.getAssignments(subjectId);
    } catch (e) {
      print(e);
    } finally {
      _isAssignmentLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createAssignment({
    required int subjectId,
    required String title,
    required String description,
    required String dueDate,
    required String dueTime,
  }) async {
    try {
      await _service.createAssignment(
        subjectId: subjectId,
        title: title,
        description: description,
        dueDate: dueDate,
        dueTime: dueTime,
      );
      await fetchAssignments(subjectId);
      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<void> deleteAssignment(int assignmentId, int subjectId) async {
    await _service.deleteAssignment(assignmentId);
    await fetchAssignments(subjectId);
  }

  Future<bool> submitAssignment({
    required int assignmentId,
    required int subjectId,
    required PlatformFile pdfFile,
    String notes = '',
  }) async {
    try {
      await _service.submitAssignment(
        assignmentId: assignmentId,
        pdfFile: pdfFile,
        notes: notes,
      );
      await fetchAssignments(subjectId);
      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<void> fetchSubmissionsForAssignment(int assignmentId) async {
    _isAssignmentLoading = true;
    notifyListeners();
    try {
      _teacherSubmissions = await _service.getSubmissionsForAssignment(assignmentId);
    } catch (e) {
      print(e);
    } finally {
      _isAssignmentLoading = false;
      notifyListeners();
    }
  }
}
