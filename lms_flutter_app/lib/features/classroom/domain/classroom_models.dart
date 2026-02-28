class Subject {
  final int id;
  final String name;
  final String code;
  final String description;
  final int teacherId;
  final bool isJoined;
  final DateTime createdAt;

  Subject({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.teacherId,
    required this.isJoined,
    required this.createdAt,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      description: json['description'] ?? '',
      teacherId: json['teacher'],
      isJoined: json['is_joined'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class Post {
  final int id;
  final int subjectId;
  final String content;
  final String? fileUrl;
  final String authorName;
  final DateTime createdAt;

  Post({
    required this.id,
    required this.subjectId,
    required this.content,
    this.fileUrl,
    required this.authorName,
    required this.createdAt,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      subjectId: json['subject'],
      content: json['content'],
      fileUrl: json['file'],
      authorName: json['author_details']['username'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class AssignmentSubmission {
  final int id;
  final int assignmentId;
  final int studentId;
  final String studentName;
  final String pdfFileUrl;
  final String notes;
  final DateTime submittedAt;

  AssignmentSubmission({
    required this.id,
    required this.assignmentId,
    required this.studentId,
    required this.studentName,
    required this.pdfFileUrl,
    required this.notes,
    required this.submittedAt,
  });

  factory AssignmentSubmission.fromJson(Map<String, dynamic> json) {
    return AssignmentSubmission(
      id: json['id'],
      assignmentId: json['assignment'],
      studentId: json['student'],
      studentName: json['student_details']?['username'] ?? 'Unknown',
      pdfFileUrl: json['pdf_file'] ?? '',
      notes: json['notes'] ?? '',
      submittedAt: DateTime.parse(json['submitted_at']),
    );
  }
}

class Assignment {
  final int id;
  final int subjectId;
  final int createdById;
  final String createdByName;
  final String title;
  final String description;
  final DateTime dueDate;
  final String dueTime;
  final DateTime createdAt;
  final int submissionCount;
  final AssignmentSubmission? mySubmission;

  Assignment({
    required this.id,
    required this.subjectId,
    required this.createdById,
    required this.createdByName,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.dueTime,
    required this.createdAt,
    required this.submissionCount,
    this.mySubmission,
  });

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: json['id'],
      subjectId: json['subject'],
      createdById: json['created_by'],
      createdByName: json['created_by_details']?['username'] ?? 'Teacher',
      title: json['title'],
      description: json['description'] ?? '',
      dueDate: DateTime.parse(json['due_date']),
      dueTime: json['due_time'],
      createdAt: DateTime.parse(json['created_at']),
      submissionCount: json['submission_count'] ?? 0,
      mySubmission: json['my_submission'] != null
          ? AssignmentSubmission.fromJson(json['my_submission'])
          : null,
    );
  }

  bool get isOverdue => DateTime.now().isAfter(dueDate);
}
