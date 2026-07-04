import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../bloc/expenses_bloc.dart';
import '../../domain/entities/expense.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  final _searchController = TextEditingController();
  
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedSort = 'Newest'; // Newest, Oldest, Highest, Lowest
  String _selectedDateRange = 'All'; // All, Today, This Week, This Month, Custom

  DateTime? _customStartDate;
  DateTime? _customEndDate;
  DateTime _selectedDailyDate = DateTime.now();

  final List<String> _categories = [
    'All',
    'Food',
    'Travel',
    'Shopping',
    'Health',
    'Subscriptions',
    'Family',
    'Friends',
    'Electronics',
    'Education',
    'Entertainment',
    'Bills',
    'Other'
  ];

  final List<String> _sortOptions = [
    'Newest',
    'Oldest',
    'Highest',
    'Lowest'
  ];

  final List<String> _dateRangeOptions = [
    'All',
    'Today',
    'This Week',
    'This Month',
    'Custom'
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  DateTime _stripTime(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  List<DateTime> _generateWeekDays() {
    final today = _stripTime(DateTime.now());
    // Generate from 5 days ago to tomorrow (7 days total)
    return List.generate(7, (index) {
      return today.subtract(Duration(days: 5 - index));
    });
  }

  bool _appliesDateFilter(DateTime date) {
    final now = DateTime.now();
    final todayMidnight = DateTime(now.year, now.month, now.day);
    final expenseMidnight = DateTime(date.year, date.month, date.day);

    switch (_selectedDateRange) {
      case 'All':
        return true;
      case 'Today':
        return expenseMidnight.isAtSameMomentAs(todayMidnight);
      case 'This Week':
        final startOfWeek = todayMidnight.subtract(Duration(days: todayMidnight.weekday - 1));
        return expenseMidnight.isAfter(startOfWeek.subtract(const Duration(seconds: 1)));
      case 'This Month':
        final startOfMonth = DateTime(now.year, now.month, 1);
        return expenseMidnight.isAfter(startOfMonth.subtract(const Duration(seconds: 1)));
      case 'Custom':
        if (_customStartDate != null && _customEndDate != null) {
          return expenseMidnight.isAfter(_customStartDate!.subtract(const Duration(seconds: 1))) &&
                 expenseMidnight.isBefore(_customEndDate!.add(const Duration(days: 1)));
        }
        return true;
      default:
        return true;
    }
  }

  void _duplicateExpense(Expense expense) {
    final duplicated = expense.copyWith(
      id: 'exp_${DateTime.now().millisecondsSinceEpoch}',
      date: DateTime.now(),
    );
    context.read<ExpensesBloc>().add(AddExpenseEvent(duplicated));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Expense duplicated successfully!')),
    );
  }

  Widget _buildWeekStrip(List<DateTime> days) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: days.length,
        itemBuilder: (context, index) {
          final day = days[index];
          final isSelected = _stripTime(day) == _stripTime(_selectedDailyDate);
          final isToday = _stripTime(day) == _stripTime(DateTime.now());

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedDailyDate = _stripTime(day);
                });
              },
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 56,
                decoration: BoxDecoration(
                  color: isSelected 
                      ? context.colors.primary 
                      : (isToday ? context.colors.primaryContainer.withOpacity(0.3) : Colors.transparent),
                  borderRadius: BorderRadius.circular(12),
                  border: isToday && !isSelected
                      ? Border.all(color: context.colors.primary, width: 1.5)
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      DateFormat('E').format(day).toUpperCase(),
                      style: context.textTheme.labelSmall?.copyWith(
                        color: isSelected ? context.colors.onPrimary : context.textTheme.labelSmall?.color,
                        fontWeight: isSelected ? FontWeight.bold : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      day.day.toString(),
                      style: context.textTheme.titleMedium?.copyWith(
                        color: isSelected ? context.colors.onPrimary : context.textTheme.titleMedium?.color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDailyTab(List<DateTime> weekDays) {
    return BlocBuilder<ExpensesBloc, ExpensesState>(
      builder: (context, state) {
        if (state is ExpensesLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is ExpensesLoaded) {
          final dayExpenses = state.expenses.where((e) {
            return _stripTime(e.date) == _stripTime(_selectedDailyDate);
          }).toList();

          final dayTotal = dayExpenses.fold<double>(0, (sum, item) => sum + item.amount);

          return Column(
            children: [
              _buildWeekStrip(weekDays),
              const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding, vertical: AppSpacing.sm),
                child: PremiumCard(
                  backgroundColor: context.colors.primary.withOpacity(0.04),
                  child: Row(
                    children: [
                      Text(
                        '${DateFormat('MMMM d, yyyy').format(_selectedDailyDate)} Total:',
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '₹${dayTotal.toStringAsFixed(2)}',
                        style: context.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.colors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: dayExpenses.isEmpty
                    ? Center(
                        child: EmptyState(
                          icon: Icons.money_off_rounded,
                          title: 'No Expenses Today',
                          subtitle: 'Tap the "+" button to add an expense for this day.',
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(AppSpacing.screenPadding),
                        itemCount: dayExpenses.length,
                        itemBuilder: (context, index) {
                          final expense = dayExpenses[index];
                          return _buildExpenseItem(expense);
                        },
                      ),
              ),
            ],
          );
        }

        if (state is ExpensesError) {
          return Center(child: Text('Error: ${state.message}'));
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildAllExpensesTab() {
    return Column(
      children: [
        _buildSearchAndFilterHeader(),
        _buildActiveFiltersStrip(),
        Expanded(
          child: BlocBuilder<ExpensesBloc, ExpensesState>(
            builder: (context, state) {
              if (state is ExpensesLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is ExpensesLoaded) {
                var list = state.expenses.where((e) {
                  if (_selectedCategory != 'All' && e.category != _selectedCategory) {
                    return false;
                  }
                  
                  final matchesSearch = e.merchant.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                                        e.description.toLowerCase().contains(_searchQuery.toLowerCase());
                  if (!matchesSearch) return false;

                  return _appliesDateFilter(e.date);
                }).toList();

                if (_selectedSort == 'Newest') {
                  list.sort((a, b) => b.date.compareTo(a.date));
                } else if (_selectedSort == 'Oldest') {
                  list.sort((a, b) => a.date.compareTo(b.date));
                } else if (_selectedSort == 'Highest') {
                  list.sort((a, b) => b.amount.compareTo(a.amount));
                } else if (_selectedSort == 'Lowest') {
                  list.sort((a, b) => a.amount.compareTo(b.amount));
                }

                if (list.isEmpty) {
                  return Center(
                    child: EmptyState(
                      icon: Icons.money_off_rounded,
                      title: 'No Expenses Found',
                      subtitle: 'Tap the "+" button to add a new expense or clear your filters.',
                    ),
                  );
                }

                final totalSpent = list.fold<double>(0, (sum, item) => sum + item.amount);

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding, vertical: AppSpacing.sm),
                      child: PremiumCard(
                        backgroundColor: context.colors.primary.withOpacity(0.04),
                        child: Row(
                          children: [
                            Text(
                              'Filtered Total:',
                              style: context.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '₹${totalSpent.toStringAsFixed(2)}',
                              style: context.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: context.colors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(AppSpacing.screenPadding),
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          final expense = list[index];
                          return _buildExpenseItem(expense);
                        },
                      ),
                    ),
                  ],
                );
              }

              if (state is ExpensesError) {
                return Center(child: Text('Error: ${state.message}'));
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final weekDays = _generateWeekDays();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Expenses',
            style: context.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Daily'),
              Tab(text: 'All Expenses'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.bar_chart_rounded),
              onPressed: () => context.push('/expenses/stats'),
              tooltip: 'View Statistics',
            ),
          ],
        ),
        floatingActionButton: Builder(
          builder: (context) {
            return FloatingActionButton(
              backgroundColor: context.colors.primary,
              foregroundColor: context.colors.onPrimary,
              child: const Icon(Icons.add_rounded),
              onPressed: () {
                final tabController = DefaultTabController.of(context);
                final isDaily = tabController.index == 0;
                if (isDaily) {
                  final formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDailyDate);
                  context.push('/expenses/add?date=$formattedDate');
                } else {
                  context.push('/expenses/add');
                }
              },
            );
          }
        ),
        body: TabBarView(
          children: [
            _buildDailyTab(weekDays),
            _buildAllExpensesTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilterHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding, vertical: AppSpacing.sm),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: 'Search merchant or description...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchQuery.isNotEmpty 
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _showCategoryFilterDialog,
                  icon: const Icon(Icons.filter_list_rounded, size: 18),
                  label: Text('Category: $_selectedCategory', overflow: TextOverflow.ellipsis),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _showSortDialog,
                  icon: const Icon(Icons.sort_rounded, size: 18),
                  label: Text('Sort: $_selectedSort', overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveFiltersStrip() {
    final showStrip = _selectedCategory != 'All' || _selectedDateRange != 'All' || _searchQuery.isNotEmpty;
    if (!showStrip) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding, vertical: 4),
      child: Row(
        children: [
          ActionChip(
            label: Text('Date: $_selectedDateRange'),
            onPressed: _showDateRangeDialog,
          ),
          const SizedBox(width: 8),
          if (_selectedCategory != 'All') ...[
            InputChip(
              label: Text('Category: $_selectedCategory'),
              onDeleted: () => setState(() => _selectedCategory = 'All'),
            ),
            const SizedBox(width: 8),
          ],
          if (_selectedDateRange != 'All') ...[
            InputChip(
              label: Text('Date: $_selectedDateRange'),
              onDeleted: () => setState(() => _selectedDateRange = 'All'),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildExpenseItem(Expense expense) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: PremiumCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        onTap: () => context.push('/expenses/detail/${expense.id}'),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: context.colors.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getCategoryIcon(expense.category),
                color: context.colors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.merchant,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${DateFormat('yyyy-MM-dd').format(expense.date)} • ${expense.paymentMethod}',
                    style: context.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${expense.amount.toStringAsFixed(2)}',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (expense.receiptPath != null)
                  const Padding(
                    padding: EdgeInsets.only(top: 4.0),
                    child: Icon(Icons.receipt_long_rounded, size: 14, color: Colors.grey),
                  ),
              ],
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded, size: 20),
              onSelected: (value) {
                if (value == 'edit') {
                  context.push('/expenses/edit/${expense.id}');
                } else if (value == 'duplicate') {
                  _duplicateExpense(expense);
                } else if (value == 'delete') {
                  _confirmDeleteExpense(expense.id);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: Colors.red))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteExpense(String id) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete Expense'),
        content: const Text('Are you sure you want to delete this expense?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<ExpensesBloc>().add(DeleteExpenseEvent(id));
              Navigator.pop(dialogCtx);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Food': return Icons.restaurant_outlined;
      case 'Travel': return Icons.directions_car_outlined;
      case 'Shopping': return Icons.shopping_bag_outlined;
      case 'Health': return Icons.favorite_border_rounded;
      case 'Subscriptions': return Icons.card_membership_outlined;
      case 'Family': return Icons.people_outline_rounded;
      case 'Friends': return Icons.person_outline_rounded;
      case 'Electronics': return Icons.memory_rounded;
      case 'Education': return Icons.school_outlined;
      case 'Entertainment': return Icons.local_play_outlined;
      case 'Bills': return Icons.receipt_outlined;
      default: return Icons.account_balance_wallet_outlined;
    }
  }

  void _showCategoryFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Category'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final cat = _categories[index];
              return ListTile(
                title: Text(cat),
                trailing: _selectedCategory == cat ? const Icon(Icons.check, color: Colors.green) : null,
                onTap: () {
                  setState(() => _selectedCategory = cat);
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _showSortDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sort By'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _sortOptions.map((sort) => ListTile(
            title: Text(sort),
            trailing: _selectedSort == sort ? const Icon(Icons.check, color: Colors.green) : null,
            onTap: () {
              setState(() => _selectedSort = sort);
              Navigator.pop(context);
            },
          )).toList(),
        ),
      ),
    );
  }

  void _showDateRangeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter by Date'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _dateRangeOptions.map((range) => ListTile(
            title: Text(range),
            trailing: _selectedDateRange == range ? const Icon(Icons.check, color: Colors.green) : null,
            onTap: () async {
              if (range == 'Custom') {
                Navigator.pop(context);
                final pickedRange = await showDateRangePicker(
                  context: this.context,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (pickedRange != null) {
                  setState(() {
                    _selectedDateRange = 'Custom';
                    _customStartDate = pickedRange.start;
                    _customEndDate = pickedRange.end;
                  });
                }
              } else {
                setState(() => _selectedDateRange = range);
                Navigator.pop(context);
              }
            },
          )).toList(),
        ),
      ),
    );
  }
}
