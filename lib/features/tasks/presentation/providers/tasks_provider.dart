import 'dart:convert'; // Added this import
import 'dart:math'; // Added this import
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/tasks_remote_datasource.dart';
import '../../data/repositories/tasks_repository_impl.dart';
import '../../domain/entities/task.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Added this import
import '../../../../core/network/dio_client.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(); // Will be initialized in main
});

final dioClientProvider = Provider<DioClient>((ref) => DioClient());

final tasksRemoteDataSourceProvider = Provider<TasksRemoteDataSource>((ref) {
  return TasksRemoteDataSource(ref.watch(dioClientProvider));
});

final tasksRepositoryProvider = Provider<TasksRepositoryImpl>((ref) {
  return TasksRepositoryImpl(ref.watch(tasksRemoteDataSourceProvider));
});

final tasksProvider = StateNotifierProvider<TasksNotifier, AsyncValue<List<Task>>>((ref) {
  return TasksNotifier(ref.watch(tasksRepositoryProvider));
});

class TasksNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  TasksNotifier(this._tasksRepository) : super(const AsyncValue.loading());

  final TasksRepositoryImpl _tasksRepository;

  Future<void> createTask(String title, String description) async {
    state = const AsyncValue.loading();
    try {
      final newTask = Task(title: title, description: description);
      // We don't await _tasksRepository.createTask(newTask) here because JSONPlaceholder doesn't persist.
      // Instead, we'll save it locally and then refetch all tasks (including local ones).

      // Save task locally
      final prefs = await SharedPreferences.getInstance();
      final String? allTasksString = prefs.getString('all_tasks');
      final List<Task> allTasks = allTasksString != null
          ? (jsonDecode(allTasksString) as List)
              .map((e) => Task.fromJson(e as Map<String, dynamic>))
              .toList()
          : [];
      
      final taskToSave = Task(
        id: allTasks.isEmpty ? 1 : (allTasks.map((t) => t.id ?? 0).reduce(max) + 1), // Assign a unique ID
        title: newTask.title,
        description: newTask.description,
        completed: newTask.completed,
      );
      allTasks.add(taskToSave);
      await prefs.setString('all_tasks', jsonEncode(allTasks.map((e) => e.toJson()).toList()));

      await fetchAllTasks(); // Refetch all tasks (including local ones)
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> fetchAllTasks() async {
    state = const AsyncValue.loading();
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? allTasksString = prefs.getString('all_tasks');

      if (allTasksString != null) {
        final List<Task> storedTasks = (jsonDecode(allTasksString) as List)
            .map((e) => Task.fromJson(e as Map<String, dynamic>))
            .toList();
        state = AsyncValue.data(storedTasks);
      } else {
        // If no tasks are stored locally, fetch from API and store them
        final apiTasks = (await _tasksRepository.getAllTasks()).take(10).toList();
        await prefs.setString('all_tasks', jsonEncode(apiTasks.map((e) => e.toJson()).toList()));
        state = AsyncValue.data(apiTasks);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleTaskCompletion(Task task) async {
    state.whenData((tasks) async {
      final updatedTasks = tasks.map((t) {
        if (t.id == task.id) {
          return Task(
            id: t.id,
            title: t.title,
            description: t.description,
            completed: !t.completed,
          );
        }
        return t;
      }).toList();
      state = AsyncValue.data(updatedTasks);

      // Save the entire updated list of tasks to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('all_tasks', jsonEncode(updatedTasks.map((e) => e.toJson()).toList()));
    });
  }

  Future<void> deleteTask(int taskId) async {
    state.whenData((tasks) async {
      final updatedTasks = tasks.where((task) => task.id != taskId).toList();
      state = AsyncValue.data(updatedTasks);

      // Save the updated list of tasks to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('all_tasks', jsonEncode(updatedTasks.map((e) => e.toJson()).toList()));
    });
  }
}