import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/life_structure.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/progress_ring.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_names.dart';
import '../../../tasks/presentation/bloc/tasks_bloc.dart';
import '../../../tasks/domain/entities/task_instance.dart';
import '../../../expenses/presentation/bloc/expenses_bloc.dart';
import '../../../expenses/domain/entities/expense.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _quoteIndex = 0;

  static const _quotes = [
    {
      "text": "Self-discipline is the only path to true freedom.",
      "author": "M. Scott Peck"
    },
    {
      "text": "The secret of your future is hidden in your daily routine.",
      "author": "Mike Murdock"
    },
    {
      "text": "You do not rise to the level of your goals. You fall to the level of your systems.",
      "author": "James Clear"
    },
    {
      "text": "Amateurs sit and wait for inspiration, the rest of us just get up and go to work.",
      "author": "Stephen King"
    },
    {
      "text": "Discipline is choosing between what you want now and what you want most.",
      "author": "Abraham Lincoln"
    },
    {
      "text": "Code is like humor. When you have to explain it, it's bad.",
      "author": "Cory House"
    },
    {
      "text": "Make it work, make it right, make it fast.",
      "author": "Kent Beck"
    }
  ];

  @override
  void initState() {
    super.initState();
    _quoteIndex =
        DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays %
            _quotes.length;
  }

  Widget _buildGreetingHeader() {
    final hour = DateTime.now().hour;
    String greeting;
    IconData greetingIcon;
    Color greetingColor;

    if (hour < 12) {
      greeting = "Good morning";
      greetingIcon = Icons.wb_twilight_rounded;
      greetingColor = Colors.amber;
    } else if (hour < 17) {
      greeting = "Good afternoon";
      greetingIcon = Icons.wb_sunny_rounded;
      greetingColor = Colors.orange;
    } else if (hour < 21) {
      greeting = "Good evening";
      greetingIcon = Icons.wb_sunny_outlined;
      greetingColor = Colors.deepOrangeAccent;
    } else {
      greeting = "Good night";
      greetingIcon = Icons.nightlight_round;
      greetingColor = Colors.purpleAccent;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: context.isDark 
                ? [context.colors.surfaceContainerHighest.withOpacity(0.4), Colors.transparent]
                : [context.colors.surfaceContainerHighest.withOpacity(0.5), Colors.transparent],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          border: Border.all(
            color: context.colors.outlineVariant.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: greetingColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(greetingIcon, size: 28, color: greetingColor),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    greeting,
                    style: context.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    DateFormat('EEEE, MMMM d').format(DateTime.now()),
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colors.onSurface.withOpacity(0.6),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreaksRow(TasksLoaded state) {
    final keyCategories = ['flutter', 'workout', 'cooking'];
    final displayStreaks =
        state.streaks.where((s) => keyCategories.contains(s.category)).toList();

    if (displayStreaks.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: displayStreaks.map((streak) {
          IconData iconData = Icons.flash_on_rounded;
          Color color = Colors.orange;
          String label = streak.category.toUpperCase();

          if (streak.category == 'flutter') {
            iconData = Icons.flutter_dash_rounded;
            color = Colors.blue;
            label = 'FLUTTER';
          } else if (streak.category == 'workout') {
            iconData = Icons.fitness_center_rounded;
            color = Colors.green;
            label = 'WORKOUT';
          } else if (streak.category == 'cooking') {
            iconData = Icons.restaurant_outlined;
            color = Colors.amber;
            label = 'COOKING';
          }

          return Container(
            margin: const EdgeInsets.only(right: AppSpacing.xs),
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: color.withOpacity(0.2), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(iconData, size: 14, color: color),
                const SizedBox(width: 6),
                Text(
                  '$label: ${streak.currentStreak} 🔥',
                  style: context.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTaskOverview(TasksLoaded state) {
    final total = state.tasks.length;
    final completed =
        state.tasks.where((t) => t.status == TaskStatus.completed).length;
    final progress = total > 0 ? completed / total : 0.0;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: context.isDark 
              ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
              : [const Color(0xFFEFF6FF), const Color(0xFFDBEAFE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: context.isDark 
              ? Colors.white.withOpacity(0.05) 
              : Colors.blue.withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            ProgressRing(
              progress: progress,
              size: 80,
              strokeWidth: 9,
              color: context.isDark ? AppColors.accentDark : context.colors.primary,
              center: Text(
                '${(progress * 100).toInt()}%',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: context.isDark ? AppColors.darkTextPrimary : context.colors.primary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Today's Progress",
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "$completed of $total tasks completed",
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colors.onSurface.withOpacity(0.65),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildStreaksRow(state),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudyRings(TasksLoaded state) {
    final studyCategories = [
      {
        'category': TaskCategory.flutter,
        'label': 'Flutter',
        'colors': [const Color(0xFF0F2027), const Color(0xFF203A43), const Color(0xFF2C5364)],
        'accent': Colors.blue,
      },
      {
        'category': TaskCategory.bca,
        'label': 'BCA',
        'colors': [const Color(0xFF1D2671), const Color(0xFFC33764)],
        'accent': Colors.indigo,
      },
      {
        'category': TaskCategory.embeddedSystems,
        'label': 'Embedded',
        'colors': [const Color(0xFF0A2F35), const Color(0xFF0F5257)],
        'accent': Colors.teal,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Study Progress'),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: studyCategories.map((item) {
            final cat = item['category'] as TaskCategory;
            final label = item['label'] as String;
            final colors = item['colors'] as List<Color>;
            final accent = item['accent'] as Color;

            final catTasks = state.tasks.where((t) {
              if (t.customCategory != null) {
                return t.customCategory == cat.name;
              }
              final index = LifeStructure.recurringTasks
                  .indexWhere((d) => d.id == t.taskId);
              if (index == -1) return false;
              return LifeStructure.recurringTasks[index].category == cat;
            }).toList();

            final total = catTasks.length;
            final completed =
                catTasks.where((t) => t.status == TaskStatus.completed).length;
            final progress = total > 0 ? completed / total : 0.0;

            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: context.isDark 
                        ? [colors[0].withOpacity(0.4), colors[1].withOpacity(0.2)]
                        : [colors[0].withOpacity(0.08), colors[1].withOpacity(0.04)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: context.isDark 
                        ? colors[0].withOpacity(0.3) 
                        : colors[0].withOpacity(0.15),
                    width: 1.5,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.xs),
                  child: Column(
                    children: [
                      ProgressRing(
                        progress: progress,
                        size: 54,
                        strokeWidth: 6,
                        color: accent,
                        center: Text(
                          '$completed/$total',
                          style: context.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: context.colors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        label,
                        style: context.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildExpensesCard(ExpensesState state) {
    final now = DateTime.now();
    double monthlyTotal = 0.0;
    double todayTotal = 0.0;

    if (state is ExpensesLoaded) {
      for (final exp in state.expenses) {
        if (exp.date.month == now.month && exp.date.year == now.year) {
          monthlyTotal += exp.amount;
        }
        if (exp.date.year == now.year &&
            exp.date.month == now.month &&
            exp.date.day == now.day) {
          todayTotal += exp.amount;
        }
      }
    }

    final currencyFormat = NumberFormat.simpleCurrency(decimalDigits: 2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Financial Health'),
        const SizedBox(height: AppSpacing.xs),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: context.isDark 
                  ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
                  : [const Color(0xFFF8FAFC), const Color(0xFFF1F5F9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: context.colors.outlineVariant.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'MONTHLY WALLET',
                      style: context.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: context.colors.onSurface.withOpacity(0.5),
                        letterSpacing: 1.0,
                      ),
                    ),
                    Icon(
                      Icons.credit_card_rounded,
                      color: context.colors.primary.withOpacity(0.5),
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Spent This Month',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: context.colors.onSurface.withOpacity(0.6),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            currencyFormat.format(monthlyTotal),
                            style: context.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: context.colors.primary,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: 48,
                      width: 1,
                      color: context.colors.outlineVariant.withOpacity(0.5),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Spent Today',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: context.colors.onSurface.withOpacity(0.6),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            currencyFormat.format(todayTotal),
                            style: context.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => context.go(RouteNames.addExpense),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add Expense', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    TextButton.icon(
                      onPressed: () => context.go(RouteNames.expenses),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: const Text('All Expenses', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyChart(ExpensesState state) {
    if (state is! ExpensesLoaded) return const SizedBox.shrink();

    final now = DateTime.now();
    final todayMidnight = DateTime(now.year, now.month, now.day);
    final last7Days =
        List.generate(7, (i) => todayMidnight.subtract(Duration(days: 6 - i)));

    final dailyTotals = <DateTime, double>{};
    for (final day in last7Days) {
      dailyTotals[day] = 0.0;
    }

    for (final exp in state.expenses) {
      final expDay = DateTime(exp.date.year, exp.date.month, exp.date.day);
      if (dailyTotals.containsKey(expDay)) {
        dailyTotals[expDay] = dailyTotals[expDay]! + exp.amount;
      }
    }

    double maxVal = 10.0;
    for (final amount in dailyTotals.values) {
      if (amount > maxVal) {
        maxVal = amount;
      }
    }

    final barGroups = last7Days.asMap().entries.map((entry) {
      final index = entry.key;
      final day = entry.value;
      final amount = dailyTotals[day] ?? 0.0;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: amount,
            gradient: LinearGradient(
              colors: [
                context.colors.primary,
                context.colors.primary.withOpacity(0.6),
              ],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
            width: 14,
            borderRadius: BorderRadius.circular(4),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: maxVal * 1.1,
              color: context.colors.primary.withOpacity(0.04),
            ),
          ),
        ],
      );
    }).toList();

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly Spend Pattern',
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 160,
            child: BarChart(
              BarChartData(
                barGroups: barGroups,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final day = last7Days[value.toInt()];
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Text(
                            DateFormat('E').format(day).substring(0, 2),
                            style: context.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: context.colors.onSurface.withOpacity(0.5),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => context.colors.surfaceContainerHighest,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final day = last7Days[group.x.toInt()];
                      final formattedDate = DateFormat('MMMd').format(day);
                      return BarTooltipItem(
                        '$formattedDate\n${NumberFormat.simpleCurrency(decimalDigits: 2).format(rod.toY)}',
                        context.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold) ?? const TextStyle(),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuoteCard() {
    final quote = _quotes[_quoteIndex];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: context.isDark 
              ? [const Color(0xFF1E1E2F), const Color(0xFF0F0F15)]
              : [const Color(0xFFFAF9F6), const Color(0xFFEFEFEF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: context.colors.outlineVariant.withOpacity(0.15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Icon(
            Icons.format_quote_rounded,
            size: 32,
            color: context.colors.primary.withOpacity(0.4),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '"${quote['text']}"',
            textAlign: TextAlign.center,
            style: context.textTheme.bodyLarge?.copyWith(
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w600,
              height: 1.4,
              letterSpacing: -0.1,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '— ${quote['author']}',
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colors.onSurface.withOpacity(0.5),
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRemainingChecklist(TasksLoaded state) {
    final remaining =
        state.tasks.where((t) => t.status == TaskStatus.pending).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Remaining Today',
          trailingLabel: 'View All',
          onTrailingTap: () => context.go(RouteNames.tasks),
        ),
        if (remaining.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.green.withOpacity(0.06),
              border: Border.all(
                color: Colors.green.withOpacity(0.15),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.green.shade400, size: 24),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'All tasks completed for today!',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: Colors.green.shade400,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: remaining.map((task) {
              final String title;
              if (task.customTitle != null) {
                title = task.customTitle!;
              } else {
                final index = LifeStructure.recurringTasks
                    .indexWhere((t) => t.id == task.taskId);
                title = index != -1
                    ? LifeStructure.recurringTasks[index].title
                    : 'Unknown Task';
              }

              return Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: context.colors.surface,
                  border: Border.all(
                    color: context.colors.outlineVariant.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(16),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
                    leading: IconButton(
                      icon: Icon(
                        Icons.radio_button_unchecked_rounded,
                        size: 24,
                        color: context.colors.primary.withOpacity(0.7),
                      ),
                      onPressed: () {
                        context.read<TasksBloc>().add(
                              UpdateTaskStatusEvent(
                                id: task.id,
                                date: task.date,
                                status: TaskStatus.completed,
                                notes: task.notes,
                              ),
                            );
                      },
                    ),
                    title: Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                    onTap: () => context.go(RouteNames.tasks),
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasksState = context.watch<TasksBloc>().state;
    final expensesState = context.watch<ExpensesBloc>().state;

    if (tasksState is TasksLoading || expensesState is ExpensesLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (tasksState is TasksError) {
      return Scaffold(
        body: Center(child: Text('Tasks Error: ${tasksState.message}')),
      );
    }

    if (expensesState is ExpensesError) {
      return Scaffold(
        body: Center(child: Text('Expenses Error: ${expensesState.message}')),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            context.read<TasksBloc>().add(LoadTasks(DateTime.now()));
            context.read<ExpensesBloc>().add(LoadExpenses());
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildGreetingHeader(),
                    const SizedBox(height: AppSpacing.xs),
                    if (tasksState is TasksLoaded) ...[
                      _buildTaskOverview(tasksState),
                      const SizedBox(height: AppSpacing.md),
                      _buildStudyRings(tasksState),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    _buildExpensesCard(expensesState),
                    const SizedBox(height: AppSpacing.md),
                    _buildWeeklyChart(expensesState),
                    const SizedBox(height: AppSpacing.md),
                    _buildQuoteCard(),
                    const SizedBox(height: AppSpacing.md),
                    if (tasksState is TasksLoaded)
                      _buildRemainingChecklist(tasksState),
                    const SizedBox(height: AppSpacing.xxl),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
