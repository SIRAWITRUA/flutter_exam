import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/task_item.dart';
import '../widgets/search_bar.dart';
import 'add_task_screen.dart';
import 'edit_task_screen.dart';
import 'task_detail_screen.dart';

enum Filter { all, pending, done }

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  Filter _filter = Filter.all;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Task> _getFilteredTasks(List<Task> tasks) {
    List<Task> filtered = tasks;
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((task) {
        return task.subject.toLowerCase().contains(_searchQuery) ||
            task.title.toLowerCase().contains(_searchQuery);
      }).toList();
    }
    switch (_filter) {
      case Filter.pending:
        filtered = filtered.where((task) => !task.isDone).toList();
        break;
      case Filter.done:
        filtered = filtered.where((task) => task.isDone).toList();
        break;
      case Filter.all:
        break;
    }
    return filtered;
  }

  Widget _buildDismissible(Task task) {
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.horizontal,
      background: Container(
        color: Colors.green,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 16.0),
        child: const Icon(
          Icons.edit,
          color: Colors.white,
        ),
      ),
      secondaryBackground: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16.0),
        child: const Icon(
          Icons.delete,
          color: Colors.white,
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // Edit action
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EditTaskScreen(task: task),
            ),
          );
          return false; // Don't dismiss
        }
        // Delete action
        return true; // Dismiss
      },
      onDismissed: (direction) {
        if (direction == DismissDirection.endToStart) {
          context.read<TaskProvider>().removeTask(task.id);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${task.title} deleted')),
          );
        }
      },
      child: TaskItem(
        key: ValueKey(task.id),
        task: task,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TaskDetailScreen(task: task),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<TaskProvider, ThemeProvider>(
      builder: (context, taskProvider, themeProvider, child) {
        final filteredTasks = _getFilteredTasks(taskProvider.tasks);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Homework & Task Manager'),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              // Dark mode toggle
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Center(
                  child: Switch(
                    value: themeProvider.themeMode == ThemeMode.dark,
                    onChanged: (value) {
                      themeProvider.toggleTheme();
                    },
                    activeThumbColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              // Filter segmented buttons with clean padding
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: SegmentedButton<Filter>(
                  segments: const [
                    ButtonSegment<Filter>(
                      value: Filter.all,
                      label: Text('All'),
                    ),
                    ButtonSegment<Filter>(
                      value: Filter.pending,
                      label: Text('Pending'),
                    ),
                    ButtonSegment<Filter>(
                      value: Filter.done,
                      label: Text('Done'),
                    ),
                  ],
                  selected: {_filter},
                  onSelectionChanged: (Set<Filter> selected) {
                    setState(() {
                      _filter = selected.first;
                    });
                  },
                ),
              ),
              CustomSearchBar(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase();
                  });
                },
              ),
              Expanded(
                child: filteredTasks.isEmpty
                    ? const Center(
                        child: Text('No tasks found.'),
                      )
                    : (_searchQuery.isEmpty && _filter == Filter.all)
                        ? ReorderableListView.builder(
                            itemCount: filteredTasks.length,
                            onReorder: taskProvider.reorderTasks,
                            itemBuilder: (context, index) {
                              final task = filteredTasks[index];
                              return _buildDismissible(task);
                            },
                          )
                        : ListView.builder(
                            itemCount: filteredTasks.length,
                            itemBuilder: (context, index) {
                              final task = filteredTasks[index];
                              return _buildDismissible(task);
                            },
                          ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              final newTask = await Navigator.push<Task?>(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddTaskScreen(),
                ),
              );
              if (newTask != null) {
                taskProvider.addTask(newTask);
              }
            },
            backgroundColor: Colors.blue,
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}