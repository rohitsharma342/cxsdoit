import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../config/theme.dart';
import '../providers/tasks_provider.dart';
import '../models/task.dart';
import '../services/data_service.dart';
import '../widgets/task_card.dart';
import '../widgets/app_drawer.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<TasksProvider>(context, listen: false);
      if (provider.tasks.isEmpty) {
        provider.loadTasks();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasksProvider = Provider.of<TasksProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterBottomSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildStatChip(
                  context,
                  'Total',
                  tasksProvider.totalTasks.toString(),
                  AppTheme.infoColor,
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  context,
                  'Pending',
                  tasksProvider.pendingTasks.toString(),
                  AppTheme.warningColor,
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  context,
                  'Overdue',
                  tasksProvider.overdueTasks.toString(),
                  AppTheme.errorColor,
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  context,
                  'Done',
                  tasksProvider.completedTasks.toString(),
                  AppTheme.successColor,
                ),
              ],
            ),
          ).animate().fadeIn().slideY(begin: -0.1),
          if (tasksProvider.statusFilter != 'All' || tasksProvider.priorityFilter != 'All')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  if (tasksProvider.statusFilter != 'All')
                    Chip(
                      label: Text(tasksProvider.statusFilter),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      onDeleted: () {
                        tasksProvider.filterByStatus('All');
                      },
                      backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
                      labelStyle: const TextStyle(color: AppTheme.primaryColor),
                    ),
                  if (tasksProvider.priorityFilter != 'All') ...[
                    const SizedBox(width: 8),
                    Chip(
                      label: Text(tasksProvider.priorityFilter),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      onDeleted: () {
                        tasksProvider.filterByPriority('All');
                      },
                      backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
                      labelStyle: const TextStyle(color: AppTheme.primaryColor),
                    ),
                  ],
                  const Spacer(),
                  TextButton(
                    onPressed: () => tasksProvider.clearFilters(),
                    child: const Text('Clear All'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: tasksProvider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppTheme.primaryColor),
                  )
                : tasksProvider.tasks.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: tasksProvider.tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasksProvider.tasks[index];
                          return TaskCard(
                            task: task,
                            onTap: () => _showTaskDetails(context, task),
                            onToggleComplete: () {
                              tasksProvider.toggleTaskCompletion(task.id);
                            },
                            onEdit: () => _showEditTaskDialog(context, task),
                            onDelete: () => _showDeleteConfirmation(context, task),
                          ).animate().fadeIn(delay: Duration(milliseconds: 50 * index)).slideX(begin: 0.1);
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context),
        child: const Icon(Icons.add),
      ).animate().scale(delay: 300.ms),
    );
  }

  Widget _buildStatChip(BuildContext context, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_outlined,
            size: 64,
            color: AppTheme.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No tasks found',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first task to get started',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    final tasksProvider = Provider.of<TasksProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter Tasks',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Text(
                  'By Status',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ['All', 'Pending', 'Completed', 'Overdue'].map((status) {
                    final isSelected = tasksProvider.statusFilter == status;
                    return FilterChip(
                      label: Text(status),
                      selected: isSelected,
                      onSelected: (selected) {
                        tasksProvider.filterByStatus(status);
                        Navigator.pop(context);
                      },
                      selectedColor: AppTheme.primaryColor,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppTheme.textPrimary,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Text(
                  'By Priority',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ['All', ...DataService.priorities].map((priority) {
                    final isSelected = tasksProvider.priorityFilter == priority;
                    return FilterChip(
                      label: Text(priority),
                      selected: isSelected,
                      onSelected: (selected) {
                        tasksProvider.filterByPriority(priority);
                        Navigator.pop(context);
                      },
                      selectedColor: AppTheme.primaryColor,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppTheme.textPrimary,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showTaskDetails(BuildContext context, Task task) {
    final dateFormat = DateFormat('MMM dd, yyyy');

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.textSecondary.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          task.title,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                decoration: task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: task.isCompleted
                              ? AppTheme.successColor.withOpacity(0.2)
                              : AppTheme.warningColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          task.isCompleted ? 'Completed' : 'Pending',
                          style: TextStyle(
                            color: task.isCompleted
                                ? AppTheme.successColor
                                : AppTheme.warningColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildDetailItem(
                    Icons.calendar_today_outlined,
                    'Due Date',
                    dateFormat.format(task.dueDate),
                  ),
                  _buildDetailItem(
                    Icons.flag_outlined,
                    'Priority',
                    task.priority,
                  ),
                  _buildDetailItem(
                    task.relatedType == 'Contact'
                        ? Icons.person_outline
                        : task.relatedType == 'Deal'
                            ? Icons.handshake_outlined
                            : Icons.task_outlined,
                    'Related To',
                    '${task.relatedTo} (${task.relatedType})',
                  ),
                  if (task.description.isNotEmpty)
                    _buildDetailItem(
                      Icons.description_outlined,
                      'Description',
                      task.description,
                    ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: task.isCompleted ? 'Mark Pending' : 'Mark Complete',
                          type: ButtonType.primary,
                          icon: task.isCompleted ? Icons.undo : Icons.check,
                          onPressed: () {
                            final tasksProvider = Provider.of<TasksProvider>(
                              context,
                              listen: false,
                            );
                            tasksProvider.toggleTaskCompletion(task.id);
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Edit',
                          type: ButtonType.outline,
                          icon: Icons.edit,
                          onPressed: () {
                            Navigator.pop(context);
                            _showEditTaskDialog(context, task);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomButton(
                          text: 'Delete',
                          type: ButtonType.secondary,
                          icon: Icons.delete,
                          onPressed: () {
                            Navigator.pop(context);
                            _showDeleteConfirmation(context, task);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.textSecondary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final relatedToController = TextEditingController();
    String selectedPriority = 'Medium';
    String selectedRelatedType = 'Contact';
    DateTime dueDate = DateTime.now().add(const Duration(days: 1));

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add New Task',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 24),
                    CustomTextField(
                      controller: titleController,
                      label: 'Task Title',
                      hint: 'Enter task title',
                      prefixIcon: Icons.task_outlined,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: descriptionController,
                      label: 'Description',
                      hint: 'Enter description',
                      prefixIcon: Icons.description_outlined,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: relatedToController,
                      label: 'Related To',
                      hint: 'Enter contact or deal name',
                      prefixIcon: Icons.link,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Related Type',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['Contact', 'Deal', 'Task'].map((type) {
                        return ChoiceChip(
                          label: Text(type),
                          selected: selectedRelatedType == type,
                          onSelected: (selected) {
                            setState(() {
                              selectedRelatedType = type;
                            });
                          },
                          selectedColor: AppTheme.primaryColor,
                          labelStyle: TextStyle(
                            color: selectedRelatedType == type
                                ? Colors.white
                                : AppTheme.textPrimary,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Priority',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: DataService.priorities.map((priority) {
                        return ChoiceChip(
                          label: Text(priority),
                          selected: selectedPriority == priority,
                          onSelected: (selected) {
                            setState(() {
                              selectedPriority = priority;
                            });
                          },
                          selectedColor: _getPriorityColor(priority),
                          labelStyle: TextStyle(
                            color: selectedPriority == priority
                                ? Colors.white
                                : AppTheme.textPrimary,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: dueDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: const ColorScheme.dark(
                                  primary: AppTheme.primaryColor,
                                  surface: AppTheme.surfaceColor,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setState(() {
                            dueDate = picked;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.cardColor),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              DateFormat('MMM dd, yyyy').format(dueDate),
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'Add Task',
                      width: double.infinity,
                      onPressed: () {
                        if (titleController.text.isNotEmpty) {
                          final tasksProvider = Provider.of<TasksProvider>(
                            context,
                            listen: false,
                          );
                          tasksProvider.addTask(
                            Task(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              title: titleController.text,
                              description: descriptionController.text,
                              relatedTo: relatedToController.text.isNotEmpty
                                  ? relatedToController.text
                                  : 'Unassigned',
                              relatedType: selectedRelatedType,
                              dueDate: dueDate,
                              priority: selectedPriority,
                              createdAt: DateTime.now(),
                            ),
                          );
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Task added successfully'),
                              backgroundColor: AppTheme.successColor,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEditTaskDialog(BuildContext context, Task task) {
    final titleController = TextEditingController(text: task.title);
    final descriptionController = TextEditingController(text: task.description);
    final relatedToController = TextEditingController(text: task.relatedTo);
    String selectedPriority = task.priority;
    String selectedRelatedType = task.relatedType;
    DateTime dueDate = task.dueDate;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Edit Task',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 24),
                    CustomTextField(
                      controller: titleController,
                      label: 'Task Title',
                      hint: 'Enter task title',
                      prefixIcon: Icons.task_outlined,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: descriptionController,
                      label: 'Description',
                      hint: 'Enter description',
                      prefixIcon: Icons.description_outlined,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: relatedToController,
                      label: 'Related To',
                      hint: 'Enter contact or deal name',
                      prefixIcon: Icons.link,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Related Type',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['Contact', 'Deal', 'Task'].map((type) {
                        return ChoiceChip(
                          label: Text(type),
                          selected: selectedRelatedType == type,
                          onSelected: (selected) {
                            setState(() {
                              selectedRelatedType = type;
                            });
                          },
                          selectedColor: AppTheme.primaryColor,
                          labelStyle: TextStyle(
                            color: selectedRelatedType == type
                                ? Colors.white
                                : AppTheme.textPrimary,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Priority',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: DataService.priorities.map((priority) {
                        return ChoiceChip(
                          label: Text(priority),
                          selected: selectedPriority == priority,
                          onSelected: (selected) {
                            setState(() {
                              selectedPriority = priority;
                            });
                          },
                          selectedColor: _getPriorityColor(priority),
                          labelStyle: TextStyle(
                            color: selectedPriority == priority
                                ? Colors.white
                                : AppTheme.textPrimary,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: dueDate,
                          firstDate: DateTime.now().subtract(const Duration(days: 365)),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: const ColorScheme.dark(
                                  primary: AppTheme.primaryColor,
                                  surface: AppTheme.surfaceColor,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setState(() {
                            dueDate = picked;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.cardColor),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              DateFormat('MMM dd, yyyy').format(dueDate),
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'Save Changes',
                      width: double.infinity,
                      onPressed: () {
                        final tasksProvider = Provider.of<TasksProvider>(
                          context,
                          listen: false,
                        );
                        tasksProvider.updateTask(
                          task.copyWith(
                            title: titleController.text,
                            description: descriptionController.text,
                            relatedTo: relatedToController.text,
                            relatedType: selectedRelatedType,
                            dueDate: dueDate,
                            priority: selectedPriority,
                          ),
                        );
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Task updated successfully'),
                            backgroundColor: AppTheme.successColor,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'High':
        return AppTheme.errorColor;
      case 'Medium':
        return AppTheme.warningColor;
      default:
        return AppTheme.infoColor;
    }
  }

  void _showDeleteConfirmation(BuildContext context, Task task) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.surfaceColor,
          title: const Text('Delete Task'),
          content: Text('Are you sure you want to delete "${task.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final tasksProvider = Provider.of<TasksProvider>(
                  context,
                  listen: false,
                );
                tasksProvider.deleteTask(task.id);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Task deleted'),
                    backgroundColor: AppTheme.errorColor,
                  ),
                );
              },
              child: const Text('Delete', style: TextStyle(color: AppTheme.errorColor)),
            ),
          ],
        );
      },
    );
  }
}
