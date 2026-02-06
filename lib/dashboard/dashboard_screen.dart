import 'dart:async';

import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../main.dart';
import 'task_model.dart';
import 'task_tile.dart';
import '../auth/auth_service.dart';
import '../auth/login_screen.dart';
import '../app/theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _supabaseService = SupabaseService();
  final _authService = AuthService();

  StreamSubscription<List<Task>>? _tasksSub;
  StreamSubscription<AuthState>? _authSub;

  List<Task> _tasks = [];
  bool _isLoading = true;
  String? _userId;

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  bool _isPendingTask(Task task) {
    return task.id.startsWith('temp_');
  }

  @override
  void initState() {
    super.initState();
    _bootstrapRealtime();
  }

  Future<void> _bootstrapRealtime() async {
    final currentUser = Supabase.instance.client.auth.currentUser;

    if (currentUser != null) {
      _startRealtimeForUser(currentUser.id);
      return;
    }

    // User not available yet. Wait until auth state produces a user.
    _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((state) {
      final user = state.session?.user;
      if (user == null) return;
      _startRealtimeForUser(user.id);
    });
  }

  void _startRealtimeForUser(String userId) {
    if (_userId == userId && _tasksSub != null) return;

    _userId = userId;
    _tasksSub?.cancel();

    setState(() {
      _isLoading = true;
    });

    _tasksSub = _supabaseService.subscribeToTasksForUser(userId).listen(
      (tasks) {
        if (!mounted) return;
        setState(() {
          _tasks = tasks;
          _isLoading = false;
        });
      },
      onError: (err) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
        _showError(err.toString());
      },
    );
  }

  Future<void> _openAddTaskSheet() async {
    final title = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const TaskSheet(),
    );

    final trimmed = title?.trim();
    if (trimmed == null || trimmed.isEmpty) return;

    await _addTaskOptimistic(trimmed);
  }

  Future<void> _openEditTaskSheet(Task task) async {
    final title = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => TaskSheet(initialTitle: task.title),
    );

    final trimmed = title?.trim();
    if (trimmed == null || trimmed.isEmpty) return;

    await _editTaskOptimistic(task, trimmed);
  }

  Future<void> _addTaskOptimistic(String title) async {
    final previous = List<Task>.from(_tasks);
    final tempId = 'temp_${DateTime.now().microsecondsSinceEpoch}';
    final optimistic = Task(id: tempId, title: title, isCompleted: false);

    setState(() {
      _tasks = [..._tasks, optimistic];
    });

    try {
      final inserted = await _supabaseService.addTask(title);

      if (inserted != null && mounted) {
        setState(() {
          _tasks = _tasks
              .map((t) => t.id == tempId ? inserted : t)
              .toList();
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _tasks = previous;
      });
      _showError(e.toString());
    }
  }

  Future<void> _editTaskOptimistic(Task task, String newTitle) async {
    final previous = List<Task>.from(_tasks);

    setState(() {
      _tasks = _tasks
          .map((t) => t.id == task.id
              ? Task(id: t.id, title: newTitle, isCompleted: t.isCompleted)
              : t)
          .toList();
    });

    try {
      await _supabaseService.updateTask(task.id, newTitle);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _tasks = previous;
      });
      _showError(e.toString());
    }
  }

  Future<void> _logout() async {
    await _authService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _toggleTheme() {
    MiniTaskHub.of(context).toggleTheme();
  }

  Future<void> _deleteTask(Task task) async {
    if (_isPendingTask(task)) {
      return;
    }
    final previous = List<Task>.from(_tasks);
    setState(() {
      _tasks = _tasks.where((t) => t.id != task.id).toList();
    });

    try {
      await _supabaseService.deleteTask(task.id);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _tasks = previous;
      });
      _showError(e.toString());
    }
  }

  Future<void> _toggleTask(Task task) async {
    if (_isPendingTask(task)) {
      return;
    }
    final previous = List<Task>.from(_tasks);
    final nextCompleted = !task.isCompleted;

    setState(() {
      _tasks = _tasks
          .map((t) => t.id == task.id
              ? Task(id: t.id, title: t.title, isCompleted: nextCompleted)
              : t)
          .toList();
    });

    try {
      await _supabaseService.toggleTaskCompletion(task.id, nextCompleted);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _tasks = previous;
      });
      _showError(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);
    final padding = AppTheme.getResponsivePadding(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Tasks',
          style: TextStyle(
            fontSize: AppTheme.getResponsiveFontSize(context, 20, tabletSize: 22, desktopSize: 24),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: _toggleTheme,
            tooltip: 'Toggle Theme',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddTaskSheet,
        child: const Icon(Icons.add),
      ),
      body: _isLoading && _tasks.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _tasks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.task_alt,
                        size: AppTheme.getResponsiveFontSize(context, 48, tabletSize: 56, desktopSize: 64),
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                      ),
                      SizedBox(height: AppTheme.getResponsiveSpacing(context, 16, tabletSize: 20, desktopSize: 24)),
                      Text(
                        'No tasks yet',
                        style: TextStyle(
                          fontSize: AppTheme.getResponsiveFontSize(context, 16, tabletSize: 18, desktopSize: 20),
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: AppTheme.getResponsiveSpacing(context, 8, tabletSize: 10, desktopSize: 12)),
                      Text(
                        'Tap the + button to add your first task',
                        style: TextStyle(
                          fontSize: AppTheme.getResponsiveFontSize(context, 14, tabletSize: 15, desktopSize: 16),
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    if (isMobile) {
                      return ListView.builder(
                        padding: EdgeInsets.all(padding),
                        itemCount: _tasks.length,
                        itemBuilder: (context, index) {
                          final task = _tasks[index];
                          return TaskTile(
                            task: task,
                            onDelete: _isPendingTask(task) ? null : () async {
                              await _deleteTask(task);
                            },
                            onToggleComplete: _isPendingTask(task) ? null : () async {
                              await _toggleTask(task);
                            },
                            onEdit: _isPendingTask(task) ? null : () => _openEditTaskSheet(task),
                          );
                        },
                      );
                    }

                    final crossAxisCount = constraints.maxWidth > 900 ? 3 : 2;
                    const childAspectRatio = 2.0;

                    return GridView.builder(
                      padding: EdgeInsets.all(padding),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: childAspectRatio,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: _tasks.length,
                      itemBuilder: (context, index) {
                        final task = _tasks[index];
                        return TaskTile(
                          task: task,
                          onDelete: () async {
                            await _deleteTask(task);
                          },
                          onToggleComplete: () async {
                            await _toggleTask(task);
                          },
                          onEdit: _isPendingTask(task) ? null : () => _openEditTaskSheet(task),
                        );
                      },
                    );
                  },
                ),
    );
  }

  @override
  void dispose() {
    _tasksSub?.cancel();
    _authSub?.cancel();
    super.dispose();
  }
}
class TaskSheet extends StatefulWidget {
  final String? initialTitle;

  const TaskSheet({
    super.key,
    this.initialTitle,
  });

  @override
  State<TaskSheet> createState() => _TaskSheetState();
}

class _TaskSheetState extends State<TaskSheet> {
  late final _controller = TextEditingController(text: widget.initialTitle ?? '');
  bool _isLoading = false;

  Future<void> _submit() async {
    final title = _controller.text.trim();
    if (title.isEmpty) return;

    setState(() => _isLoading = true);
    if (!mounted) return;
    Navigator.pop(context, title);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = AppTheme.getScreenWidth(context);
    final padding = AppTheme.getResponsivePadding(context);
    final isEditing = (widget.initialTitle ?? '').isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(
        left: padding,
        right: padding,
        top: padding,
        bottom: MediaQuery.of(context).viewInsets.bottom + padding,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: screenWidth > 600 ? 400 : double.infinity,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isEditing ? 'Edit Task' : 'Add New Task',
              style: TextStyle(
                fontSize: AppTheme.getResponsiveFontSize(context, 18, tabletSize: 20, desktopSize: 22),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: AppTheme.getResponsiveSpacing(context, 16, tabletSize: 18, desktopSize: 20)),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(hintText: 'Task title'),
              style: TextStyle(
                fontSize: AppTheme.getResponsiveFontSize(context, 16, tabletSize: 17, desktopSize: 18),
              ),
              autofocus: true,
            ),
            SizedBox(height: AppTheme.getResponsiveSpacing(context, 16, tabletSize: 18, desktopSize: 20)),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        isEditing ? 'Save Changes' : 'Add Task',
                        style: TextStyle(
                          fontSize: AppTheme.getResponsiveFontSize(context, 16, tabletSize: 17, desktopSize: 18),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
