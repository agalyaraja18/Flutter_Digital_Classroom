import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'classroom_provider.dart';
import '../domain/classroom_models.dart';

class AssignmentDetailScreen extends StatefulWidget {
  final Assignment assignment;
  final Subject subject;
  final bool isTeacher;

  const AssignmentDetailScreen({
    super.key,
    required this.assignment,
    required this.subject,
    required this.isTeacher,
  });

  @override
  State<AssignmentDetailScreen> createState() => _AssignmentDetailScreenState();
}

class _AssignmentDetailScreenState extends State<AssignmentDetailScreen> {
  PlatformFile? _selectedFile;
  final _notesCtrl = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.isTeacher) {
      Future.microtask(() => Provider.of<ClassroomProvider>(context, listen: false)
          .fetchSubmissionsForAssignment(widget.assignment.id));
    }
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not launch $urlString')));
      }
    }
  }

  Future<void> _pickPdf() async {
    final result = await FilePicker.platform
        .pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (result != null) {
      setState(() => _selectedFile = result.files.first);
    }
  }

  Future<void> _submit() async {
    if (_selectedFile == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please select a PDF file')));
      return;
    }
    setState(() => _isSubmitting = true);
    final success = await Provider.of<ClassroomProvider>(context, listen: false)
        .submitAssignment(
      assignmentId: widget.assignment.id,
      subjectId: widget.subject.id,
      pdfFile: _selectedFile!,
      notes: _notesCtrl.text,
    );
    setState(() => _isSubmitting = false);
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('✅ Assignment submitted successfully!'),
                backgroundColor: Colors.green));
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('❌ Submission failed. Please try again.'),
                backgroundColor: Colors.red));
      }
    }
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final assignment = widget.assignment;
    final isOverdue = assignment.dueDate.isBefore(DateTime.now());
    final dueDateStr =
        '${assignment.dueDate.day}/${assignment.dueDate.month}/${assignment.dueDate.year}';
    final alreadySubmitted = assignment.mySubmission != null;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(assignment.title),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<ClassroomProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Assignment details card ──────────────────────────────
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(assignment.title,
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('Posted by ${assignment.createdByName}',
                            style: TextStyle(color: Colors.grey[600])),
                        const SizedBox(height: 12),
                        if (assignment.description.isNotEmpty)
                          Text(assignment.description,
                              style: TextStyle(
                                  color: Colors.grey[800], fontSize: 15)),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildInfoChip(
                              Icons.calendar_today,
                              'Due: $dueDateStr at ${assignment.dueTime}',
                              isOverdue ? Colors.red : Colors.blue,
                            ),
                            if (isOverdue)
                              _buildInfoChip(Icons.warning_amber_rounded,
                                  'Overdue', Colors.red),
                            if (widget.isTeacher)
                              _buildInfoChip(
                                  Icons.people,
                                  '${assignment.submissionCount} submission(s)',
                                  Colors.purple),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ── STUDENT: Submission section ──────────────────────────
                if (!widget.isTeacher) ...[
                  if (alreadySubmitted) ...[
                    // Already submitted view
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      color: Colors.green[50],
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.check_circle,
                                    color: Colors.green),
                                const SizedBox(width: 8),
                                const Text('Assignment Submitted',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colors.green)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Submitted on: ${assignment.mySubmission!.submittedAt.toLocal().toString().split('.')[0]}',
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                            if (assignment.mySubmission!.notes.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text('Note: ${assignment.mySubmission!.notes}',
                                  style: TextStyle(color: Colors.grey[700])),
                            ],
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: () =>
                                  _launchUrl(assignment.mySubmission!.pdfFileUrl),
                              icon: const Icon(Icons.picture_as_pdf),
                              label: const Text('View Submitted PDF'),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    // Upload form
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Submit Your Assignment',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _notesCtrl,
                              maxLines: 3,
                              decoration: InputDecoration(
                                labelText: 'Notes (optional)',
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // PDF Pick button
                            OutlinedButton.icon(
                              onPressed: _pickPdf,
                              icon: const Icon(Icons.upload_file),
                              label: Text(_selectedFile == null
                                  ? 'Select PDF File'
                                  : _selectedFile!.name),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 48),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                                side: BorderSide(
                                  color: _selectedFile != null
                                      ? Colors.green
                                      : Colors.blue,
                                ),
                                foregroundColor: _selectedFile != null
                                    ? Colors.green
                                    : Colors.blue,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton.icon(
                                onPressed: (isOverdue && !alreadySubmitted)
                                    ? null
                                    : (_isSubmitting ? null : _submit),
                                icon: _isSubmitting
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white))
                                    : const Icon(Icons.send),
                                label: Text(_isSubmitting
                                    ? 'Submitting...'
                                    : isOverdue
                                        ? 'Deadline Passed'
                                        : 'Submit Assignment'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      isOverdue ? Colors.grey : Colors.blue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],

                // ── TEACHER: Submissions list ────────────────────────────
                if (widget.isTeacher) ...[
                  const Text('Student Submissions',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 12),
                  if (provider.isAssignmentLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (provider.teacherSubmissions.isEmpty)
                    Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.inbox_outlined,
                                  size: 48, color: Colors.grey[400]),
                              const SizedBox(height: 8),
                              Text('No submissions yet',
                                  style: TextStyle(
                                      color: Colors.grey[600], fontSize: 16)),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: provider.teacherSubmissions.length,
                      itemBuilder: (context, index) {
                        final sub = provider.teacherSubmissions[index];
                        return Card(
                          elevation: 1,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue[50],
                              child: Text(
                                sub.studentName[0].toUpperCase(),
                                style: const TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(sub.studentName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    'Submitted: ${sub.submittedAt.toLocal().toString().split('.')[0]}',
                                    style: const TextStyle(fontSize: 12)),
                                if (sub.notes.isNotEmpty)
                                  Text('Note: ${sub.notes}',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[700])),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.picture_as_pdf,
                                  color: Colors.red),
                              tooltip: 'View PDF',
                              onPressed: () => _launchUrl(sub.pdfFileUrl),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
