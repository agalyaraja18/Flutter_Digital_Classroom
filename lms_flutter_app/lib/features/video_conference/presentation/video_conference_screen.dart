import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'video_conference_provider.dart';
import '../../classroom/presentation/classroom_provider.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import 'video_call_screen.dart';

class VideoConferenceScreen extends StatefulWidget {
  const VideoConferenceScreen({super.key});

  @override
  State<VideoConferenceScreen> createState() => _VideoConferenceScreenState();
}

class _VideoConferenceScreenState extends State<VideoConferenceScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<VideoConferenceProvider>(context, listen: false).fetchConferences();
      Provider.of<ClassroomProvider>(context, listen: false).fetchSubjects();
    });
  }

  void _showCreateDialog() {
    final titleController = TextEditingController();
    int? selectedSubjectId;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Start New Conference'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Consumer<ClassroomProvider>(
                builder: (context, classroom, _) {
                  // Only subjects taught by the teacher
                  final userId = Provider.of<AuthProvider>(context, listen: false).user?.id;
                  final mySubjects = classroom.subjects.where((s) => s.teacherId == userId).toList();
                  
                  if (mySubjects.isEmpty) return const Text('No subjects to host classes for.');

                  return DropdownButtonFormField<int>(
                    decoration: const InputDecoration(labelText: 'Subject'),
                    items: mySubjects.map((s) => DropdownMenuItem(
                      value: s.id,
                      child: Text(s.name),
                    )).toList(),
                    onChanged: (val) {
                      setDialogState(() => selectedSubjectId = val);
                    },
                  );
                },
              ),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Topic/Title'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (selectedSubjectId != null && titleController.text.isNotEmpty) {
                  final conf = await Provider.of<VideoConferenceProvider>(context, listen: false)
                      .createConference(selectedSubjectId!, titleController.text);
                  
                  if (conf != null) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Conference started!'))
                    );
                  }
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
    final auth = Provider.of<AuthProvider>(context);
    final isTeacher = auth.user?.isTeacher ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Live Classes')),
      body: Consumer<VideoConferenceProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator());
          
          if (provider.conferences.isEmpty) {
            return const Center(child: Text('No active conferences right now.'));
          }

          return ListView.builder(
            itemCount: provider.conferences.length,
            itemBuilder: (context, index) {
              final conf = provider.conferences[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  conf.title,
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  conf.subjectName,
                                  style: TextStyle(color: Colors.blue[700], fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.live_tv, size: 16, color: Colors.green),
                                SizedBox(width: 4),
                                Text('LIVE', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('Hosted by: ${conf.hostName}'),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (isTeacher && auth.user?.id == conf.hostId)
                            TextButton.icon(
                              onPressed: () => provider.endConference(conf.id),
                              icon: const Icon(Icons.stop, color: Colors.red),
                              label: const Text('End', style: TextStyle(color: Colors.red)),
                            ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => VideoCallScreen(
                                    roomName: conf.roomName,
                                    userName: auth.user?.username ?? 'User',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.video_call),
                            label: const Text('Join Class'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue[600],
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: isTeacher
          ? FloatingActionButton.extended(
              onPressed: _showCreateDialog,
              label: const Text('Start Live'),
              icon: const Icon(Icons.add_to_queue),
            )
          : null,
    );
  }
}
