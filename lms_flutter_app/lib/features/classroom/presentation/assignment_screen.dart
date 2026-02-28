import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import 'classroom_provider.dart';
import '../domain/classroom_models.dart';
import 'assignment_detail_screen.dart';

class AssignmentScreen extends StatefulWidget {
  final Subject subject;
  const AssignmentScreen({super.key, required this.subject});

  @override
  State<AssignmentScreen> createState() => _AssignmentScreenState();
}

class _AssignmentScreenState extends State<AssignmentScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<ClassroomProvider>(context, listen: false)
            .fetchAssignments(widget.subject.id));
  }

  void _showCreateAssignmentDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    DateTime? pickedDate;
    TimeOfDay? pickedTime;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Create Assignment',
              style: TextStyle(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    prefixIcon: const Icon(Icons.title),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    prefixIcon: const Icon(Icons.description),
                  ),
                ),
                const SizedBox(height: 12),
                // Date picker
                InkWell(
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 7)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (d != null) setDialogState(() => pickedDate = d);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, color: Colors.grey),
                        const SizedBox(width: 8),
                        Text(
                          pickedDate == null
                              ? 'Pick due date'
                              : '${pickedDate!.year}-${pickedDate!.month.toString().padLeft(2, '0')}-${pickedDate!.day.toString().padLeft(2, '0')}',
                          style: TextStyle(
                              color: pickedDate == null
                                  ? Colors.grey
                                  : Colors.black),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Time picker
                InkWell(
                  onTap: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: const TimeOfDay(hour: 23, minute: 59),
                    );
                    if (t != null) setDialogState(() => pickedTime = t);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time, color: Colors.grey),
                        const SizedBox(width: 8),
                        Text(
                          pickedTime == null
                              ? 'Pick due time'
                              : pickedTime!.format(context),
                          style: TextStyle(
                              color: pickedTime == null
                                  ? Colors.grey
                                  : Colors.black),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8))),
              onPressed: () async {
                if (titleCtrl.text.isEmpty ||
                    pickedDate == null ||
                    pickedTime == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Please fill in all required fields')));
                  return;
                }
                final dueDate =
                    '${pickedDate!.year}-${pickedDate!.month.toString().padLeft(2, '0')}-${pickedDate!.day.toString().padLeft(2, '0')}';
                final dueTime =
                    '${pickedTime!.hour.toString().padLeft(2, '0')}:${pickedTime!.minute.toString().padLeft(2, '0')}:00';

                Navigator.pop(ctx);
                final success = await Provider.of<ClassroomProvider>(
                        context,
                        listen: false)
                    .createAssignment(
                  subjectId: widget.subject.id,
                  title: titleCtrl.text,
                  description: descCtrl.text,
                  dueDate: dueDate,
                  dueTime: dueTime,
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(success
                          ? '✅ Assignment created!'
                          : '❌ Failed to create assignment')));
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ClassroomProvider, AuthProvider>(
      builder: (context, provider, auth, child) {
        final isTeacher = auth.user?.id == widget.subject.teacherId;

        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            title: Text('${widget.subject.name} — Assignments'),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: provider.isAssignmentLoading
              ? const Center(child: CircularProgressIndicator())
              : provider.assignments.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.assignment_outlined,
                              size: 72, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text('No assignments yet',
                              style: TextStyle(
                                  fontSize: 18, color: Colors.grey[600])),
                          if (isTeacher) ...[
                            const SizedBox(height: 8),
                            Text('Tap + to create the first assignment',
                                style: TextStyle(color: Colors.grey[400])),
                          ]
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: provider.assignments.length,
                      itemBuilder: (context, index) {
                        final assignment = provider.assignments[index];
                        return _AssignmentCard(
                          assignment: assignment,
                          isTeacher: isTeacher,
                          subject: widget.subject,
                          onDelete: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Delete Assignment'),
                                content: const Text(
                                    'Are you sure? All submissions will also be deleted.'),
                                actions: [
                                  TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: const Text('Cancel')),
                                  TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, true),
                                      child: const Text('Delete',
                                          style: TextStyle(
                                              color: Colors.red))),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await provider.deleteAssignment(
                                  assignment.id, widget.subject.id);
                            }
                          },
                        );
                      },
                    ),
          floatingActionButton: isTeacher
              ? FloatingActionButton.extended(
                  onPressed: _showCreateAssignmentDialog,
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Assignment'),
                )
              : null,
        );
      },
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  final Assignment assignment;
  final bool isTeacher;
  final Subject subject;
  final VoidCallback onDelete;

  const _AssignmentCard({
    required this.assignment,
    required this.isTeacher,
    required this.subject,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isOverdue = assignment.dueDate.isBefore(DateTime.now());
    final submitted = assignment.mySubmission != null;
    final dueDateStr =
        '${assignment.dueDate.day}/${assignment.dueDate.month}/${assignment.dueDate.year}';
    final dueTimeStr = assignment.dueTime;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AssignmentDetailScreen(
                assignment: assignment,
                subject: subject,
                isTeacher: isTeacher,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      assignment.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  if (isTeacher)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: onDelete,
                    ),
                ],
              ),
              if (assignment.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  assignment.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.calendar_today,
                      size: 14,
                      color: isOverdue ? Colors.red : Colors.blue),
                  const SizedBox(width: 4),
                  Text(
                    'Due: $dueDateStr at $dueTimeStr',
                    style: TextStyle(
                        color: isOverdue ? Colors.red : Colors.blue,
                        fontWeight: FontWeight.w500,
                        fontSize: 13),
                  ),
                  const Spacer(),
                  if (!isTeacher)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: submitted
                            ? Colors.green[50]
                            : isOverdue
                                ? Colors.red[50]
                                : Colors.orange[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: submitted
                              ? Colors.green
                              : isOverdue
                                  ? Colors.red
                                  : Colors.orange,
                        ),
                      ),
                      child: Text(
                        submitted
                            ? '✓ Submitted'
                            : isOverdue
                                ? 'Overdue'
                                : 'Pending',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: submitted
                              ? Colors.green[700]
                              : isOverdue
                                  ? Colors.red[700]
                                  : Colors.orange[700],
                        ),
                      ),
                    ),
                  if (isTeacher)
                    Text(
                      '${assignment.submissionCount} Submission(s)',
                      style:
                          TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
