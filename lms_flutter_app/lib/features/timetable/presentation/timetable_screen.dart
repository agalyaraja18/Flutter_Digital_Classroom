import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'timetable_provider.dart';
import '../domain/timetable_models.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final provider = Provider.of<TimetableProvider>(context, listen: false);
      provider.fetchTeachers();
      provider.fetchEntries();
    });
  }

  void _showAddDialog() {
    final subjectController = TextEditingController();
    final roomController = TextEditingController();
    final depController = TextEditingController();
    final secController = TextEditingController();
    final semController = TextEditingController();
    String day = 'Monday';
    TimeOfDay start = const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay end = const TimeOfDay(hour: 10, minute: 0);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Entry'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: subjectController, decoration: const InputDecoration(labelText: 'Subject')),
                TextField(controller: roomController, decoration: const InputDecoration(labelText: 'Room')),
                // Teacher input for metadata
                TextField(controller: depController, decoration: const InputDecoration(labelText: 'Department (e.g. CS)')),
                TextField(controller: secController, decoration: const InputDecoration(labelText: 'Section (e.g. A)')),
                TextField(controller: semController, decoration: const InputDecoration(labelText: 'Year/Semester (e.g. 1)')),
                DropdownButton<String>(
                  value: day,
                  onChanged: (v) => setState(() => day = v!),
                  items: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']
                      .map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                ),
                ListTile(
                  title: Text('Start: ${start.format(context)}'),
                  onTap: () async {
                    final t = await showTimePicker(context: context, initialTime: start);
                    if (t != null) setState(() => start = t);
                  },
                ),
                ListTile(
                  title: Text('End: ${end.format(context)}'),
                  onTap: () async {
                    final t = await showTimePicker(context: context, initialTime: end);
                    if (t != null) setState(() => end = t);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                await Provider.of<TimetableProvider>(context, listen: false).createEntry({
                  'subject': subjectController.text,
                  'room': roomController.text,
                  'day_of_week': day,
                  'start_time': '${start.hour}:${start.minute}:00',
                  'end_time': '${end.hour}:${end.minute}:00',
                  'department': depController.text,
                  'section': secController.text,
                  'semester': semController.text,
                });
                Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<TimetableProvider>(
          builder: (context, provider, _) {
            if (provider.department != null) {
              return Text('${provider.department} - ${provider.semester} - ${provider.section}');
            }
            return const Text('Timetable');
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              final depController = TextEditingController(text: Provider.of<TimetableProvider>(context, listen: false).department);
              final secController = TextEditingController(text: Provider.of<TimetableProvider>(context, listen: false).section);
              final semController = TextEditingController(text: Provider.of<TimetableProvider>(context, listen: false).semester);
              
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Filter Timetable'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(controller: depController, decoration: const InputDecoration(labelText: 'Department')),
                      TextField(controller: secController, decoration: const InputDecoration(labelText: 'Section')),
                      TextField(controller: semController, decoration: const InputDecoration(labelText: 'Year/Semester')),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        // Clear filters
                        Provider.of<TimetableProvider>(context, listen: false).setFilters(department: null, section: null, semester: null);
                        Navigator.pop(ctx);
                      },
                      child: const Text('Clear'),
                    ),
                    TextButton(
                      onPressed: () {
                        Provider.of<TimetableProvider>(context, listen: false).setFilters(
                          department: depController.text,
                          section: secController.text,
                          semester: semController.text,
                        );
                        Navigator.pop(ctx);
                      },
                      child: const Text('Apply'),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Consumer<TimetableProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator());
          
          return DefaultTabController(
            length: 7,
            child: Column(
              children: [
                const TabBar(
                  isScrollable: true,
                  tabs: [
                    Tab(text: 'Mon'), Tab(text: 'Tue'), Tab(text: 'Wed'),
                    Tab(text: 'Thu'), Tab(text: 'Fri'), Tab(text: 'Sat'), Tab(text: 'Sun'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']
                        .map((day) {
                          final entries = provider.entries.where((e) => e.dayOfWeek == day).toList();
                           if (entries.isEmpty) return const Center(child: Text('No classes'));
                           return ListView.builder(
                             itemCount: entries.length,
                             itemBuilder: (context, index) {
                               final entry = entries[index];
                               return ListTile(
                                 title: Text(entry.subject),
                                 subtitle: Text('${entry.startTime.substring(0,5)} - ${entry.endTime.substring(0,5)} | ${entry.room}'),
                                 trailing: IconButton(
                                   icon: const Icon(Icons.delete),
                                   onPressed: () => provider.deleteEntry(entry.id),
                                 ),
                               );
                             },
                           );
                        }).toList(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
