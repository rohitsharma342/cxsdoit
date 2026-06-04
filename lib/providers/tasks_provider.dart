import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/data_service.dart';

class TasksProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  List<Task> _filteredTasks = [];
  bool _isLoading = false;
  String _statusFilter = 'All';
  String _priorityFilter = 'All';

  List<Task> get tasks => _filteredTasks.isEmpty && _statusFilter == 'All' && _priorityFilter == 'All'
      ? _tasks
      : _filteredTasks;
  bool get isLoading => _isLoading;
  String get statusFilter => _statusFilter;
  String get priorityFilter => _priorityFilter;

  int get totalTasks => _tasks.length;
  int get completedTasks => _tasks.where((t) => t.isCompleted).length;
  int get pendingTasks => _tasks.where((t) => !t.isCompleted).length;
  int get overdueTasks =>
      _tasks.where((t) => !t.isCompleted && t.dueDate.isBefore(DateTime.now())).length;

  List<Task> get upcomingTasks => _tasks
      .where((t) => !t.isCompleted && t.dueDate.isAfter(DateTime.now()))
      .toList()
    ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    _tasks = DataService.mockTasks;
    _filteredTasks = _tasks;
    _isLoading = false;
    notifyListeners();
  }

  void filterByStatus(String status) {
    _statusFilter = status;
    _applyFilters();
  }

  void filterByPriority(String priority) {
    _priorityFilter = priority;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredTasks = _tasks.where((task) {
      bool matchesStatus = true;
      if (_statusFilter == 'Completed') {
        matchesStatus = task.isCompleted;
      } else if (_statusFilter == 'Pending') {
        matchesStatus = !task.isCompleted;
      } else if (_statusFilter == 'Overdue') {
        matchesStatus = !task.isCompleted && task.dueDate.isBefore(DateTime.now());
      }

      final matchesPriority = _priorityFilter == 'All' || task.priority == _priorityFilter;
      return matchesStatus && matchesPriority;
    }).toList();
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _tasks.insert(0, task);
    _applyFilters();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      _applyFilters();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> toggleTaskCompletion(String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(isCompleted: !_tasks[index].isCompleted);
      _applyFilters();
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _tasks.removeWhere((t) => t.id == id);
    _applyFilters();
    _isLoading = false;
    notifyListeners();
  }

  void clearFilters() {
    _statusFilter = 'All';
    _priorityFilter = 'All';
    _filteredTasks = _tasks;
    notifyListeners();
  }
}
