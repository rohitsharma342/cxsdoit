import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../config/theme.dart';
import '../providers/deals_provider.dart';
import '../models/deal.dart';
import '../services/data_service.dart';
import '../widgets/deal_card.dart';
import '../widgets/pipeline_stage.dart';
import '../widgets/app_drawer.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';

class DealsScreen extends StatefulWidget {
  const DealsScreen({super.key});

  @override
  State<DealsScreen> createState() => _DealsScreenState();
}

class _DealsScreenState extends State<DealsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<DealsProvider>(context, listen: false);
      if (provider.deals.isEmpty) {
        provider.loadDeals();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dealsProvider = Provider.of<DealsProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Deals'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterBottomSheet(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondary,
          tabs: const [
            Tab(text: 'Pipeline'),
            Tab(text: 'List'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPipelineView(dealsProvider),
          _buildListView(dealsProvider),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDealDialog(context),
        child: const Icon(Icons.add),
      ).animate().scale(delay: 300.ms),
    );
  }

  Widget _buildPipelineView(DealsProvider dealsProvider) {
    if (dealsProvider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      );
    }

    final stages = DataService.dealStages.where((s) => s != 'Closed Lost').toList();

    return SingleChildScrollView(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: stages.map((stage) {
          return SizedBox(
            height: MediaQuery.of(context).size.height - 200,
            child: PipelineStage(
              stageName: stage,
              deals: dealsProvider.getDealsByStage(stage),
              onDealStageMoved: (deal, newStage) {
                dealsProvider.updateDealStage(deal.id, newStage);
              },
              onDealTap: (deal) => _showDealDetails(context, deal),
            ),
          );
        }).toList(),
      ),
    ).animate().fadeIn();
  }

  Widget _buildListView(DealsProvider dealsProvider) {
    if (dealsProvider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      );
    }

    if (dealsProvider.deals.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 16, bottom: 80),
      itemCount: dealsProvider.deals.length,
      itemBuilder: (context, index) {
        final deal = dealsProvider.deals[index];
        return DealCard(
          deal: deal,
          onTap: () => _showDealDetails(context, deal),
          onEdit: () => _showEditDealDialog(context, deal),
          onDelete: () => _showDeleteConfirmation(context, deal),
        ).animate().fadeIn(delay: Duration(milliseconds: 50 * index)).slideX(begin: 0.1);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.handshake_outlined,
            size: 64,
            color: AppTheme.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No deals found',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first deal to get started',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    final dealsProvider = Provider.of<DealsProvider>(context, listen: false);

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
                  'Filter Deals',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Text(
                  'By Stage',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ['All', ...DataService.dealStages].map((stage) {
                    final isSelected = dealsProvider.stageFilter == stage;
                    return FilterChip(
                      label: Text(stage),
                      selected: isSelected,
                      onSelected: (selected) {
                        dealsProvider.filterByStage(stage);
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
                    final isSelected = dealsProvider.priorityFilter == priority;
                    return FilterChip(
                      label: Text(priority),
                      selected: isSelected,
                      onSelected: (selected) {
                        dealsProvider.filterByPriority(priority);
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
                if (dealsProvider.stageFilter != 'All' || dealsProvider.priorityFilter != 'All')
                  TextButton(
                    onPressed: () {
                      dealsProvider.clearFilters();
                      Navigator.pop(context);
                    },
                    child: const Text('Clear Filters'),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDealDetails(BuildContext context, Deal deal) {
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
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
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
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
                  Text(
                    deal.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          deal.stage,
                          style: const TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _getPriorityColor(deal.priority).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          deal.priority,
                          style: TextStyle(
                            color: _getPriorityColor(deal.priority),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.cardColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Deal Value',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              currencyFormat.format(deal.value),
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Expected Close',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              dateFormat.format(deal.expectedCloseDate),
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildDetailItem(Icons.person_outline, 'Contact', deal.contactName),
                  if (deal.description.isNotEmpty)
                    _buildDetailItem(Icons.description_outlined, 'Description', deal.description),
                  _buildDetailItem(
                    Icons.calendar_today_outlined,
                    'Created',
                    dateFormat.format(deal.createdAt),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Edit',
                          type: ButtonType.outline,
                          icon: Icons.edit,
                          onPressed: () {
                            Navigator.pop(context);
                            _showEditDealDialog(context, deal);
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
                            _showDeleteConfirmation(context, deal);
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

  void _showAddDealDialog(BuildContext context) {
    final titleController = TextEditingController();
    final valueController = TextEditingController();
    final contactController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedStage = 'Qualification';
    String selectedPriority = 'Medium';
    DateTime expectedCloseDate = DateTime.now().add(const Duration(days: 30));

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
                      'Add New Deal',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 24),
                    CustomTextField(
                      controller: titleController,
                      label: 'Deal Title',
                      hint: 'Enter deal title',
                      prefixIcon: Icons.title,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: valueController,
                      label: 'Deal Value (\$)',
                      hint: 'Enter deal value',
                      prefixIcon: Icons.attach_money,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: contactController,
                      label: 'Contact Name',
                      hint: 'Enter contact name',
                      prefixIcon: Icons.person_outline,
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
                    Text(
                      'Stage',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: DataService.dealStages.where((s) => s != 'Closed Won' && s != 'Closed Lost').map((stage) {
                        return ChoiceChip(
                          label: Text(stage),
                          selected: selectedStage == stage,
                          onSelected: (selected) {
                            setState(() {
                              selectedStage = stage;
                            });
                          },
                          selectedColor: AppTheme.primaryColor,
                          labelStyle: TextStyle(
                            color: selectedStage == stage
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
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'Add Deal',
                      width: double.infinity,
                      onPressed: () {
                        if (titleController.text.isNotEmpty &&
                            valueController.text.isNotEmpty) {
                          final dealsProvider = Provider.of<DealsProvider>(
                            context,
                            listen: false,
                          );
                          dealsProvider.addDeal(
                            Deal(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              title: titleController.text,
                              contactName: contactController.text,
                              value: double.tryParse(valueController.text) ?? 0,
                              stage: selectedStage,
                              expectedCloseDate: expectedCloseDate,
                              priority: selectedPriority,
                              description: descriptionController.text,
                              createdAt: DateTime.now(),
                            ),
                          );
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Deal added successfully'),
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

  void _showEditDealDialog(BuildContext context, Deal deal) {
    final titleController = TextEditingController(text: deal.title);
    final valueController = TextEditingController(text: deal.value.toString());
    final contactController = TextEditingController(text: deal.contactName);
    final descriptionController = TextEditingController(text: deal.description);
    String selectedStage = deal.stage;
    String selectedPriority = deal.priority;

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
                      'Edit Deal',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 24),
                    CustomTextField(
                      controller: titleController,
                      label: 'Deal Title',
                      hint: 'Enter deal title',
                      prefixIcon: Icons.title,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: valueController,
                      label: 'Deal Value (\$)',
                      hint: 'Enter deal value',
                      prefixIcon: Icons.attach_money,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: contactController,
                      label: 'Contact Name',
                      hint: 'Enter contact name',
                      prefixIcon: Icons.person_outline,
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
                    Text(
                      'Stage',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: DataService.dealStages.map((stage) {
                        return ChoiceChip(
                          label: Text(stage),
                          selected: selectedStage == stage,
                          onSelected: (selected) {
                            setState(() {
                              selectedStage = stage;
                            });
                          },
                          selectedColor: AppTheme.primaryColor,
                          labelStyle: TextStyle(
                            color: selectedStage == stage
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
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'Save Changes',
                      width: double.infinity,
                      onPressed: () {
                        final dealsProvider = Provider.of<DealsProvider>(
                          context,
                          listen: false,
                        );
                        dealsProvider.updateDeal(
                          deal.copyWith(
                            title: titleController.text,
                            value: double.tryParse(valueController.text) ?? deal.value,
                            contactName: contactController.text,
                            description: descriptionController.text,
                            stage: selectedStage,
                            priority: selectedPriority,
                          ),
                        );
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Deal updated successfully'),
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

  void _showDeleteConfirmation(BuildContext context, Deal deal) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.surfaceColor,
          title: const Text('Delete Deal'),
          content: Text('Are you sure you want to delete "${deal.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final dealsProvider = Provider.of<DealsProvider>(
                  context,
                  listen: false,
                );
                dealsProvider.deleteDeal(deal.id);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Deal deleted'),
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
