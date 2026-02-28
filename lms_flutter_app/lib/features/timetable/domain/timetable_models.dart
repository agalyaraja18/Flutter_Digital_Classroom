class TimetableEntry {
  final int id;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final String subject;
  final String room;
  final String color;
  final String department;
  final String section;
  final String semester;

  TimetableEntry({
    required this.id,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.subject,
    required this.room,
    required this.color,
    required this.department,
    required this.section,
    required this.semester,
  });

  factory TimetableEntry.fromJson(Map<String, dynamic> json) {
    return TimetableEntry(
      id: json['id'],
      dayOfWeek: json['day_of_week'],
      startTime: json['start_time'],
      endTime: json['end_time'],
      subject: json['subject'],
      room: json['room'] ?? '',
      color: json['color'] ?? '#2196F3',
      department: json['department'] ?? 'General',
      section: json['section'] ?? 'A',
      semester: json['semester'] ?? '1',
    );
  }
}
