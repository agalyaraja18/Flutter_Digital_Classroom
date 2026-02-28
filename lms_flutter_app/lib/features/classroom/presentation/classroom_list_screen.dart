import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import 'classroom_provider.dart';
import '../domain/classroom_models.dart';
import 'subject_detail_screen.dart';

class ClassroomListScreen extends StatefulWidget {
  const ClassroomListScreen({super.key});

  @override
  State<ClassroomListScreen> createState() => _ClassroomListScreenState();
}

class _ClassroomListScreenState extends State<ClassroomListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => 
      Provider.of<ClassroomProvider>(context, listen: false).fetchSubjects()
    );
  }

  void _showCreateDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Subject'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Subject Name')),
            TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final subject = await Provider.of<ClassroomProvider>(context, listen: false)
                  .createSubject(nameController.text, descController.text);
              
              if (subject != null && mounted) {
                _showCodeDialog(subject.code);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showCodeDialog(String code) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Subject Created!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Share this code with students:'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(code, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: code));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copied!')));
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showJoinDialog() {
    final codeController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Join Subject'),
        content: TextField(controller: codeController, decoration: const InputDecoration(labelText: 'Subject Code')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              try {
                await Provider.of<ClassroomProvider>(context, listen: false)
                    .joinSubject(codeController.text);
                Navigator.pop(ctx);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
              }
            },
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Classroom')),
      body: Consumer<ClassroomProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator());
          if (provider.subjects.isEmpty) return const Center(child: Text('No subjects found. Join or create one!'));
          return ListView.builder(
            itemCount: provider.subjects.length,
            itemBuilder: (context, index) {
              final subject = provider.subjects[index];
              return Consumer<AuthProvider>(
                builder: (context, auth, _) {
                  final isTeacher = auth.user?.isTeacher ?? false;
                  final isOwner = auth.user?.id == subject.teacherId;

                  return Card(
                    child: ListTile(
                      title: Text(subject.name),
                      subtitle: Text(subject.description),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isOwner)
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Delete Subject'),
                                    content: const Text('Are you sure you want to delete this subject?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  await provider.deleteSubject(subject.id);
                                }
                              },
                            )
                          else if (!isTeacher) // Student
                            IconButton(
                              icon: const Icon(Icons.exit_to_app),
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Leave Subject'),
                                    content: const Text('Are you sure you want to leave this subject?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Leave')),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  await provider.leaveSubject(subject.id);
                                }
                              },
                            ),
                          const SizedBox(width: 8),
                          if (isOwner) Text(subject.code, style: const TextStyle(fontWeight: FontWeight.bold))
                        ],
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SubjectDetailScreen(subject: subject),
                          ),
                        );
                      },
                    ),
                  );
                }
              );
            },
          );
        },
      ),
      floatingActionButton: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          final isTeacher = auth.user?.isTeacher ?? false;
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              FloatingActionButton(
                heroTag: 'join',
                onPressed: _showJoinDialog,
                child: const Icon(Icons.group_add),
              ),
              if (isTeacher) ...[
                const SizedBox(height: 10),
                FloatingActionButton(
                  heroTag: 'create',
                  onPressed: _showCreateDialog,
                  child: const Icon(Icons.add),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
