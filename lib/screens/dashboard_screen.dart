import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../config/theme.dart';
import '../config/routes.dart';
import '../providers/auth_provider.dart';
import '../providers/contacts_provider.dart';
import '../providers/deals_provider.dart';
import '../providers/tasks_provider.dart';
import '../widgets/summary_card.dart';
import '../widgets/app_drawer.dart';
import '../widgets/task_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _searchController = TextEditingController();
  int _notificationCount = 5;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final contactsProvider = Provider.of<ContactsProvider>(context, listen: false);
    final dealsProvider = Provider.of<DealsProvider>(context, listen: false);
    final tasksProvider = Provider.of<TasksProvider>(context, listen: false);

    await Future.wait([
      contactsProvider.loadContacts(),
      dealsProvider.loadDeals(),
      tasksProvider.loadTasks(),
    ]);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final contactsProvider = Provider.of<ContactsProvider>(context);
    final dealsProvider = Provider.of<DealsProvider>(context);
    final tasksProvider = Provider.of<TasksProvider>(context);
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back,',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              authProvider.currentUser?.name ?? 'User',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {
                  setState(() {
                    _notificationCount = 0;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No new notifications'),
                      backgroundColor: AppTheme.surfaceColor,
                    ),
                  );
                },
              ),
              if (_notificationCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppTheme.errorColor,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      _notificationCount.toString(),
                      style: const TextStyle(fontSize: 10, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: AppTheme.primaryColor,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Search contacts, deals, tasks...',
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.search, color: AppTheme.textSecondary),
                    hintStyle: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              ).animate().fadeIn(delay: 100.ms).slideY(begin: -0.1),
              const SizedBox(height: 24),
              Text(
                'Overview',
                style: Theme.of(context).textTheme.headlineSmall,
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.1,
                children: [
                  SummaryCard(
                    title: 'Total Contacts',
                    value: contactsProvider.totalContacts.toString(),
                    icon: Icons.people_outline,
                    iconColor: AppTheme.infoColor,
                    subtitle: '${contactsProvider.activeContacts} active',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.contacts),
                  ).animate().fadeIn(delay: 300.ms).scale(begin: const Offset(0.9, 0.9)),
                  SummaryCard(
                    title: 'Active Deals',
                    value: dealsProvider.activeDeals.toString(),
                    icon: Icons.handshake_outlined,
                    iconColor: AppTheme.warningColor,
                    subtitle: currencyFormat.format(dealsProvider.totalValue),
                    onTap: () => Navigator.pushNamed(context, AppRoutes.deals),
                  ).animate().fadeIn(delay: 400.ms).scale(begin: const Offset(0.9, 0.9)),
                  SummaryCard(
                    title: 'Pending Tasks',
                    value: tasksProvider.pendingTasks.toString(),
                    icon: Icons.task_outlined,
                    iconColor: AppTheme.primaryColor,
                    subtitle: '${tasksProvider.overdueTasks} overdue',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.tasks),
                  ).animate().fadeIn(delay: 500.ms).scale(begin: const Offset(0.9, 0.9)),
                  SummaryCard(
                    title: 'Won Deals',
                    value: currencyFormat.format(dealsProvider.closedWonValue),
                    icon: Icons.trending_up,
                    iconColor: AppTheme.successColor,
                    subtitle: 'This month',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.deals),
                  ).animate().fadeIn(delay: 600.ms).scale(begin: const Offset(0.9, 0.9)),
                ],
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pipeline Overview',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.deals),
                    child: const Text('View All'),
                  ),
                ],
              ).animate().fadeIn(delay: 700.ms),
              const SizedBox(height: 16),
              SizedBox(
                height: 120,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildPipelineItem(
                      context,
                      'Qualification',
                      dealsProvider.getDealsByStage('Qualification').length,
                      Colors.blue,
                    ),
                    _buildPipelineItem(
                      context,
                      'Discovery',
                      dealsProvider.getDealsByStage('Discovery').length,
                      Colors.purple,
                    ),
                    _buildPipelineItem(
                      context,
                      'Proposal',
                      dealsProvider.getDealsByStage('Proposal').length,
                      Colors.orange,
                    ),
                    _buildPipelineItem(
                      context,
                      'Negotiation',
                      dealsProvider.getDealsByStage('Negotiation').length,
                      Colors.amber,
                    ),
                    _buildPipelineItem(
                      context,
                      'Closed Won',
                      dealsProvider.getDealsByStage('Closed Won').length,
                      AppTheme.successColor,
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 800.ms).slideX(begin: 0.1),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Upcoming Tasks',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.tasks),
                    child: const Text('View All'),
                  ),
                ],
              ).animate().fadeIn(delay: 900.ms),
              const SizedBox(height: 8),
              if (tasksProvider.upcomingTasks.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 48,
                          color: AppTheme.primaryColor.withOpacity(0.5),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No upcoming tasks',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...tasksProvider.upcomingTasks.take(3).map(
                      (task) => TaskCard(
                        task: task,
                        onToggleComplete: () {
                          tasksProvider.toggleTaskCompletion(task.id);
                        },
                        onTap: () => Navigator.pushNamed(context, AppRoutes.tasks),
                      ).animate().fadeIn(delay: 1000.ms).slideX(begin: 0.1),
                    ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showAddItemBottomSheet(context);
        },
        icon: const Icon(Icons.add),
        label: const Text('Add New'),
      ).animate().scale(delay: 1100.ms),
    );
  }

  Widget _buildPipelineItem(BuildContext context, String stage, int count, Color color) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const Spacer(),
          Text(
            count.toString(),
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            stage,
            style: Theme.of(context).textTheme.bodySmall,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _showAddItemBottomSheet(BuildContext context) {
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
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.textSecondary.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Add New',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),
                _buildAddOption(
                  context,
                  icon: Icons.person_add_outlined,
                  title: 'New Contact',
                  subtitle: 'Add a new contact to your CRM',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, AppRoutes.contacts);
                  },
                ),
                const SizedBox(height: 12),
                _buildAddOption(
                  context,
                  icon: Icons.handshake_outlined,
                  title: 'New Deal',
                  subtitle: 'Create a new sales deal',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, AppRoutes.deals);
                  },
                ),
                const SizedBox(height: 12),
                _buildAddOption(
                  context,
                  icon: Icons.task_outlined,
                  title: 'New Task',
                  subtitle: 'Add a task or reminder',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, AppRoutes.tasks);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAddOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppTheme.primaryColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
