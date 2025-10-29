import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_task_manager/features/tasks/presentation/pages/create_task_page.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Added this import
import 'package:smart_task_manager/features/tasks/presentation/providers/tasks_provider.dart';

class TasksListPage extends ConsumerStatefulWidget {
  const TasksListPage({super.key});

  @override
  ConsumerState<TasksListPage> createState() => _TasksListPageState();
}

class _TasksListPageState extends ConsumerState<TasksListPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    // Fetch tasks when the page is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(tasksProvider.notifier).fetchAllTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasksState = ref.watch(tasksProvider);

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Search tasks...',
                  border: InputBorder.none,
                ),
                onChanged: (query) {
                  setState(() {}); // Rebuild the widget on query change
                },
              )
            : const Text('Task Manager'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  setState(() {});
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CreateTaskPage()),
              ).then((_) {
                // Refresh tasks when returning from CreateTaskPage
                ref.read(tasksProvider.notifier).fetchAllTasks();
              });
            },
          ),
        ],
      ),
      body: tasksState.when(
        data: (tasks) {
          final searchQuery = _searchController.text.toLowerCase();
          final filteredTasks = tasks.where((task) {
            final title = task.title?.toLowerCase() ?? '';
            final description = task.description?.toLowerCase() ?? '';
            return title.contains(searchQuery) || description.contains(searchQuery);
          }).toList();

          if (filteredTasks.isEmpty) {
            return const Center(
              child: Text('No tasks found.'),
            );
          }
          return ListView.builder(
            itemCount: filteredTasks.length,
            itemBuilder: (context, index) {
              final task = filteredTasks[index];
              return Dismissible(
                key: ValueKey(task.id), // Unique key for Dismissible
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                direction: DismissDirection.endToStart,
                onDismissed: (direction) {
                  if (task.id != null) {
                    ref.read(tasksProvider.notifier).deleteTask(task.id!); // Call deleteTask
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Task "${task.title ?? 'No Title'}" dismissed')),
                    );
                  }
                },
                child: Card(
                  margin: const EdgeInsets.all(8.0),
                  child: ListTile(
                    title: Text(task.title ?? 'No Title'), // Handle null
                    subtitle: Text(task.description ?? 'No Description'), // Handle null
                    trailing: Checkbox(
                      value: task.completed,
                      onChanged: (bool? value) {
                        if (value != null) {
                          ref.read(tasksProvider.notifier).toggleTaskCompletion(task);
                        }
                      },
                    ),
                    onTap: () {
                      // Navigate to task details page later
                    },
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}