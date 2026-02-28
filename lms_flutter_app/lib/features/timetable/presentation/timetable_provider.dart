import 'package:flutter/material.dart';
import '../data/timetable_service.dart';
import '../../auth/domain/user_model.dart';
import '../domain/timetable_models.dart';

class TimetableProvider with ChangeNotifier {
  final TimetableService _service = TimetableService();
  List<TimetableEntry> _entries = [];
  List<User> _teachers = [];
  int? _selectedTeacherId;
  String? _department;
  String? _section;
  String? _semester;
  bool _isLoading = false;

  List<TimetableEntry> get entries => _entries;
  List<User> get teachers => _teachers;
  int? get selectedTeacherId => _selectedTeacherId;
  String? get department => _department;
  String? get section => _section;
  String? get semester => _semester;
  
  bool get isLoading => _isLoading;

  Future<void> fetchTeachers() async {
    try {
      _teachers = await _service.getTeachers();
      notifyListeners();
    } catch (e) {
      print(e);
    }
  }

  void selectTeacher(int? teacherId) {
    _selectedTeacherId = teacherId;
    _department = null;
    _section = null;
    _semester = null;
    notifyListeners();
    fetchEntries();
  }

  void setFilters({String? department, String? section, String? semester}) {
    _department = department;
    _section = section;
    _semester = semester;
    _selectedTeacherId = null; // Clear manual teacher selection if filters are used
    notifyListeners();
    fetchEntries();
  }

  Future<void> fetchEntries() async {
    _isLoading = true;
    notifyListeners();
    try {
      _entries = await _service.getEntries(
        teacherId: _selectedTeacherId,
        department: _department,
        section: _section,
        semester: _semester,
      );
    } catch (e) {
      print(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createEntry(Map<String, dynamic> data) async {
    await _service.createEntry(data);
    await fetchEntries();
  }

  Future<void> deleteEntry(int id) async {
    await _service.deleteEntry(id);
    await fetchEntries();
  }
}
