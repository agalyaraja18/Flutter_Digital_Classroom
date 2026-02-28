import 'package:flutter/material.dart';
import '../domain/video_conference_model.dart';
import '../data/video_conference_service.dart';

class VideoConferenceProvider with ChangeNotifier {
  final VideoConferenceService _service = VideoConferenceService();
  List<VideoConference> _conferences = [];
  bool _isLoading = false;

  List<VideoConference> get conferences => _conferences;
  bool get isLoading => _isLoading;

  Future<void> fetchConferences() async {
    _isLoading = true;
    notifyListeners();
    try {
      _conferences = await _service.getConferences();
    } catch (e) {
      print('Error fetching conferences: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<VideoConference?> createConference(int subjectId, String title) async {
    _isLoading = true;
    notifyListeners();
    try {
      final conference = await _service.createConference(subjectId, title);
      _conferences.insert(0, conference);
      return conference;
    } catch (e) {
      print('Error creating conference: $e');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> endConference(int id) async {
    try {
      await _service.endConference(id);
      _conferences.removeWhere((c) => c.id == id);
      notifyListeners();
    } catch (e) {
      print('Error ending conference: $e');
    }
  }
}
