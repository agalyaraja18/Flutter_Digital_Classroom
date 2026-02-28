import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import 'classroom_provider.dart';
import '../domain/classroom_models.dart';
import 'package:url_launcher/url_launcher.dart';
import 'assignment_screen.dart';

class SubjectDetailScreen extends StatefulWidget {
  final Subject subject;

  const SubjectDetailScreen({super.key, required this.subject});

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() =>
        Provider.of<ClassroomProvider>(context, listen: false).fetchPosts());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddPostDialog() {
    final contentController = TextEditingController();
    PlatformFile? selectedFile;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Post'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: contentController,
                decoration: const InputDecoration(labelText: 'Content'),
                maxLines: 3,
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.attach_file),
                label: Text(selectedFile?.name ?? 'Attach PDF'),
                onPressed: () async {
                  FilePickerResult? result = await FilePicker.platform.pickFiles(
                    type: FileType.custom,
                    allowedExtensions: ['pdf'],
                  );
                  if (result != null) {
                    setState(() => selectedFile = result.files.first);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                await Provider.of<ClassroomProvider>(context, listen: false)
                    .createPost(
                        widget.subject.id, contentController.text, selectedFile);
                Navigator.pop(ctx);
              },
              child: const Text('Post'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not launch $urlString')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subject.name),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.feed_outlined), text: 'Posts'),
            Tab(icon: Icon(Icons.assignment_outlined), text: 'Assignments'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ── Posts tab ──────────────────────────────────────────────────
          Consumer<ClassroomProvider>(
            builder: (context, provider, child) {
              final posts = provider.posts
                  .where((p) => p.subjectId == widget.subject.id)
                  .toList();
              if (provider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (posts.isEmpty) {
                return const Center(child: Text('No posts yet.'));
              }
              return ListView.builder(
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  final post = posts[index];
                  return Card(
                    margin: const EdgeInsets.all(8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(post.authorName,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 5),
                          Text(post.content),
                          if (post.fileUrl != null)
                            TextButton.icon(
                              icon: const Icon(Icons.picture_as_pdf),
                              label: const Text('View PDF'),
                              onPressed: () => _launchUrl(post.fileUrl!),
                            ),
                          Text(post.createdAt.toString(),
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),

          // ── Assignments tab ───────────────────────────────────────────
          AssignmentScreen(subject: widget.subject),
        ],
      ),
      floatingActionButton: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          final isTeacher = auth.user?.id == widget.subject.teacherId;
          // Show "Add Post" FAB only on the Posts tab for teachers
          return AnimatedBuilder(
            animation: _tabController,
            builder: (context, _) {
              if (_tabController.index == 0 && isTeacher) {
                return FloatingActionButton(
                  onPressed: _showAddPostDialog,
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.add_comment),
                );
              }
              return const SizedBox.shrink();
            },
          );
        },
      ),
    );
  }
}
