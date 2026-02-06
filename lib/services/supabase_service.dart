import 'package:supabase_flutter/supabase_flutter.dart';
import '../dashboard/task_model.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Task>> fetchTasks() async {
    final user = _client.auth.currentUser;

    if (user == null) return [];

    final response = await _client
        .from('tasks')
        .select()
        .eq('user_id', user.id)
        .order('created_at');

    return (response as List)
        .map((task) => Task.fromJson(task))
        .toList();
  }

  Future<Task?> addTask(String title) async {
    final user = _client.auth.currentUser;

    if (user == null) return null;

    final inserted = await _client
        .from('tasks')
        .insert({
          'title': title,
          'user_id': user.id,
          'is_completed': false,
        })
        .select()
        .single();

    return Task.fromJson(inserted);
  }

  Future<void> deleteTask(String taskId) async {
    await _client.from('tasks').delete().eq('id', taskId);
  }

  Future<void> toggleTaskCompletion(String taskId, bool isCompleted) async {
    await _client
        .from('tasks')
        .update({'is_completed': isCompleted})
        .eq('id', taskId);
  }

  Future<void> updateTask(String taskId, String title) async {
    await _client
        .from('tasks')
        .update({'title': title})
        .eq('id', taskId);
  }

  Stream<List<Task>> subscribeToTasks() {
    final user = _client.auth.currentUser;
    if (user == null) return const Stream.empty();

    return subscribeToTasksForUser(user.id);
  }

  Stream<List<Task>> subscribeToTasksForUser(String userId) {
    return _client
        .from('tasks')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at')
        .map((data) => (data as List).map((json) => Task.fromJson(json)).toList());
  }
}
