class VideoConference {
  final int id;
  final int subjectId;
  final String subjectName;
  final String title;
  final String roomName;
  final int hostId;
  final String hostName;
  final bool isActive;
  final DateTime createdAt;

  VideoConference({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.title,
    required this.roomName,
    required this.hostId,
    required this.hostName,
    required this.isActive,
    required this.createdAt,
  });

  factory VideoConference.fromJson(Map<String, dynamic> json) {
    return VideoConference(
      id: json['id'],
      subjectId: json['subject'],
      subjectName: json['subject_name'],
      title: json['title'],
      roomName: json['room_name'],
      hostId: json['host'],
      hostName: json['host_name'],
      isActive: json['is_active'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
