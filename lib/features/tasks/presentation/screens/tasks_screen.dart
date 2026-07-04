import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:confetti/confetti.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/life_structure.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../bloc/tasks_bloc.dart';
import '../../domain/entities/task_instance.dart';
import '../../domain/entities/streak_record.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen>
    with SingleTickerProviderStateMixin {
  late ConfettiController _confettiController;
  AnimationController? _animationController;
  Animation<Offset>? _slideAnimation;
  Animation<double>? _scaleAnimation;
  Animation<double>? _opacityAnimation;
  DateTime _selectedDate = DateTime.now();
  String? _overlayEmoji;
  bool _showOverlay = false;

  void _playOverlayAnimation(bool completed) {
    setState(() {
      _overlayEmoji = completed ? '🎉' : '😢';
      _showOverlay = true;
    });
    _animationController?.forward(from: 0.0).then((_) {
      if (mounted) {
        setState(() {
          _showOverlay = false;
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));

    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animationController = controller;

    _slideAnimation = TweenSequence<Offset>([
      TweenSequenceItem(
        tween:
            Tween<Offset>(begin: const Offset(0, -1.5), end: const Offset(0, 0))
                .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 35.0,
      ),
      TweenSequenceItem(
        tween: ConstantTween<Offset>(const Offset(0, 0)),
        weight: 45.0,
      ),
      TweenSequenceItem(
        tween:
            Tween<Offset>(begin: const Offset(0, 0), end: const Offset(0, -2.0))
                .chain(CurveTween(curve: Curves.easeInBack)),
        weight: 20.0,
      ),
    ]).animate(controller);

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.7, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 35.0,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 65.0,
      ),
    ]).animate(controller);

    _opacityAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 20.0,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 60.0,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 20.0,
      ),
    ]).animate(controller);
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _animationController?.dispose();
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

  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = _stripTime(date);
    });
    context.read<TasksBloc>().add(LoadTasks(_selectedDate));
  }

  void _triggerMilestoneConfetti() {
    _confettiController.play();
  }

  @override
  Widget build(BuildContext context) {
    final weekDays = _generateWeekDays();

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: Text(
              'Tasks',
              style: context.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.calendar_month_outlined),
                onPressed: () => _selectDateFromCalendar(context),
                tooltip: 'Select Date',
              ),
              IconButton(
                icon: const Icon(Icons.bar_chart_rounded),
                onPressed: () => _showStatsModal(context),
                tooltip: 'Statistics',
              ),
            ],
          ),
          body: BlocConsumer<TasksBloc, TasksState>(
            listener: (context, state) {
              if (state is TasksLoaded) {
                // Trigger confetti if overall or key streaks just reached a milestone (like multiples of 7)
                final keyStreaks = state.streaks.where((s) =>
                    (s.category == 'flutter' ||
                        s.category == 'workout' ||
                        s.category == 'cooking') &&
                    s.currentStreak > 0 &&
                    s.currentStreak % 7 == 0);

                // Track if last completed was today to avoid repeating on reload
                final completedToday = state.tasks.every((t) =>
                    t.status == TaskStatus.completed ||
                    t.status == TaskStatus.skipped);
                if (keyStreaks.isNotEmpty && completedToday) {
                  _triggerMilestoneConfetti();
                }
              }
            },
            builder: (context, state) {
              if (state is TasksLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is TasksLoaded) {
                final categories = LifeStructure.allCategories;

                // Group tasks by category
                final tasksByCategory = <TaskCategory, List<TaskInstance>>{};
                for (final cat in categories) {
                  tasksByCategory[cat] = state.tasks.where((task) {
                    if (task.customCategory != null) {
                      return task.customCategory == cat.name;
                    }
                    final index = LifeStructure.recurringTasks
                        .indexWhere((d) => d.id == task.taskId);
                    if (index == -1) return false;
                    return LifeStructure.recurringTasks[index].category == cat;
                  }).toList();
                }

                // Show all categories so tasks can be added under any of them
                final activeCategories = categories;

                return Column(
                  children: [
                    // Horizontal Week Strip
                    _buildWeekStrip(weekDays),
                    const Divider(),

                    // Streak Bar
                    _buildStreakHeader(state.streaks),

                    // Task Lists
                    Expanded(
                      child: activeCategories.isEmpty
                          ? Center(
                              child: EmptyState(
                                icon: Icons.celebration_rounded,
                                title: 'All Clear',
                                subtitle: 'No tasks scheduled for this day.',
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(
                                  AppSpacing.screenPadding),
                              itemCount: activeCategories.length,
                              itemBuilder: (context, index) {
                                final category = activeCategories[index];
                                final categoryTasks =
                                    tasksByCategory[category]!;

                                return _buildCategorySection(
                                    category, categoryTasks);
                              },
                            ),
                    ),
                  ],
                );
              }

              if (state is TasksError) {
                return Center(child: Text('Error: ${state.message}'));
              }

              return const SizedBox.shrink();
            },
          ),
        ),
        // Confetti Widget overlay
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Colors.green,
              Colors.blue,
              Colors.pink,
              Colors.orange,
              Colors.purple,
              AppColors.accent,
            ],
          ),
        ),
        if (_showOverlay &&
            _slideAnimation != null &&
            _opacityAnimation != null &&
            _scaleAnimation != null)
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 20,
            right: 20,
            child: IgnorePointer(
              child: SlideTransition(
                position: _slideAnimation!,
                child: FadeTransition(
                  opacity: _opacityAnimation!,
                  child: ScaleTransition(
                    scale: _scaleAnimation!,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 14),
                          decoration: BoxDecoration(
                            color: context.colors.surface.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _overlayEmoji == '🎉'
                                  ? Colors.green.withOpacity(0.4)
                                  : Colors.grey.withOpacity(0.3),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: _overlayEmoji == '🎉'
                                      ? Colors.green.withOpacity(0.15)
                                      : Colors.grey.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  _overlayEmoji ?? '🎉',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _overlayEmoji == '🎉'
                                          ? 'Task Completed'
                                          : 'Task Reset',
                                      style: context.textTheme.titleMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: context.colors.onSurface,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _overlayEmoji == '🎉'
                                          ? 'Awesome work! Keep the streak going!'
                                          : 'Task has been set back to pending.',
                                      style:
                                          context.textTheme.bodySmall?.copyWith(
                                        color: context.colors.onSurfaceVariant,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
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
          final isSelected = _stripTime(day) == _stripTime(_selectedDate);
          final isToday = _stripTime(day) == _stripTime(DateTime.now());

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: InkWell(
              onTap: () => _onDateSelected(day),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 56,
                decoration: BoxDecoration(
                  color: isSelected
                      ? context.colors.primary
                      : (isToday
                          ? context.colors.primaryContainer.withOpacity(0.3)
                          : Colors.transparent),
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
                        color: isSelected
                            ? context.colors.onPrimary
                            : context.textTheme.labelSmall?.color,
                        fontWeight: isSelected ? FontWeight.bold : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      day.day.toString(),
                      style: context.textTheme.titleMedium?.copyWith(
                        color: isSelected
                            ? context.colors.onPrimary
                            : context.textTheme.titleMedium?.color,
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

  Widget _buildStreakHeader(List<StreakRecord> streaks) {
    // We only display study, workout, cooking
    final displayStreaks = streaks
        .where((s) =>
            s.category == 'flutter' ||
            s.category == 'workout' ||
            s.category == 'cooking')
        .toList();

    if (displayStreaks.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding, vertical: AppSpacing.sm),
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
            margin: const EdgeInsets.only(right: AppSpacing.md),
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: 8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withOpacity(0.2), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(iconData, size: 16, color: color),
                const SizedBox(width: 6),
                Text(
                  '$label: ',
                  style: context.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                Text(
                  '${streak.currentStreak} 🔥',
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

  Widget _buildCategorySection(
      TaskCategory category, List<TaskInstance> tasks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding:
              const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.sm),
          child: Row(
            children: [
              Icon(category.icon, size: 20, color: category.color),
              const SizedBox(width: 8),
              Text(
                category.label,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: category.color,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: Icon(Icons.add_circle_outline_rounded,
                    size: 20, color: category.color),
                onPressed: () => _showAddTaskDialog(context, category),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'Add Task',
              ),
              const Spacer(),
              // Mini progress fraction
              if (tasks.isNotEmpty)
                Text(
                  '${tasks.where((t) => t.status == TaskStatus.completed).length}/${tasks.length}',
                  style: context.textTheme.bodySmall,
                ),
            ],
          ),
        ),
        if (tasks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Text(
              'No tasks',
              style: context.textTheme.bodySmall
                  ?.copyWith(color: Colors.grey.shade500),
            ),
          )
        else
          Column(
            children: tasks.map((task) => _buildTaskItem(task)).toList(),
          ),
      ],
    );
  }

  String _formatNotificationTime(int hour, int minute) {
    final hr = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final min = minute.toString().padLeft(2, '0');
    final ampm = hour >= 12 ? 'PM' : 'AM';
    return '$hr:$min $ampm';
  }

  void _showAddTaskDialog(BuildContext context, TaskCategory category) {
    final controller = TextEditingController();
    TimeOfDay? selectedTime;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Add Task to ${category.label}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: controller,
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'Enter task name...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  InkWell(
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (time != null) {
                        setState(() {
                          selectedTime = time;
                        });
                      }
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                      decoration: BoxDecoration(
                        border:
                            Border.all(color: context.colors.outlineVariant),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.notifications_active_outlined,
                              color: context.colors.primary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            selectedTime != null
                                ? 'Notify at: ${selectedTime!.format(context)}'
                                : 'Set Reminder Time',
                            style: TextStyle(
                              color: selectedTime != null
                                  ? context.colors.primary
                                  : null,
                              fontWeight:
                                  selectedTime != null ? FontWeight.bold : null,
                            ),
                          ),
                          const Spacer(),
                          if (selectedTime != null)
                            IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 16),
                              onPressed: () {
                                setState(() {
                                  selectedTime = null;
                                });
                              },
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    final text = controller.text.trim();
                    if (text.isNotEmpty) {
                      this.context.read<TasksBloc>().add(
                            AddTaskEvent(
                              title: text,
                              category: category,
                              date: _selectedDate,
                              notificationHour: selectedTime?.hour,
                              notificationMinute: selectedTime?.minute,
                            ),
                          );
                    }
                    Navigator.pop(context);
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildTaskItem(TaskInstance task) {
    final String title;
    if (task.customTitle != null) {
      title = task.customTitle!;
    } else {
      final index =
          LifeStructure.recurringTasks.indexWhere((t) => t.id == task.taskId);
      title = index != -1
          ? LifeStructure.recurringTasks[index].title
          : 'Unknown Task';
    }

    Color statusColor = Colors.grey;
    IconData statusIcon = Icons.radio_button_unchecked_rounded;

    if (task.status == TaskStatus.completed) {
      statusColor = Colors.green;
      statusIcon = Icons.check_circle_rounded;
    } else if (task.status == TaskStatus.skipped) {
      statusColor = Colors.grey.shade400;
      statusIcon = Icons.do_not_disturb_on_rounded;
    } else if (task.status == TaskStatus.movedToTomorrow) {
      statusColor = Colors.orange;
      statusIcon = Icons.next_plan_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: PremiumCard(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Row(
          children: [
            // Check Circle/Toggle Completion
            IconButton(
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return ScaleTransition(
                    scale: Tween<double>(begin: 0.7, end: 1.0).animate(
                        CurvedAnimation(
                            parent: animation, curve: Curves.easeOutBack)),
                    child: child,
                  );
                },
                child: Icon(
                  statusIcon,
                  key: ValueKey<IconData>(statusIcon),
                  color: statusColor,
                  size: 28,
                ),
              ),
              onPressed: () {
                final newStatus = task.status == TaskStatus.completed
                    ? TaskStatus.pending
                    : TaskStatus.completed;
                _playOverlayAnimation(newStatus == TaskStatus.completed);
                context.read<TasksBloc>().add(
                      UpdateTaskStatusEvent(
                        id: task.id,
                        date: task.date,
                        status: newStatus,
                        notes: task.notes,
                      ),
                    );
              },
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.textTheme.titleMedium?.copyWith(
                      decoration: task.status == TaskStatus.completed
                          ? TextDecoration.lineThrough
                          : null,
                      color: task.status == TaskStatus.skipped
                          ? context.textTheme.titleMedium?.color
                              ?.withOpacity(0.5)
                          : null,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (task.notificationHour != null &&
                      task.notificationMinute != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.notifications_active_rounded,
                          size: 14,
                          color: task.status == TaskStatus.completed
                              ? Colors.grey.shade400
                              : context.colors.primary.withOpacity(0.7),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatNotificationTime(
                              task.notificationHour!, task.notificationMinute!),
                          style: context.textTheme.labelSmall?.copyWith(
                            color: task.status == TaskStatus.completed
                                ? Colors.grey.shade400
                                : context.colors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (task.notes.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      task.notes,
                      style: context.textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Options PopupMenu
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (value) => _handleTaskAction(value, task),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'skip',
                  child: Row(
                    children: [
                      Icon(Icons.skip_next_rounded, size: 20),
                      SizedBox(width: 8),
                      Text('Skip Today'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'move',
                  child: Row(
                    children: [
                      Icon(Icons.arrow_forward_rounded, size: 20),
                      SizedBox(width: 8),
                      Text('Move to Tomorrow'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'note',
                  child: Row(
                    children: [
                      Icon(Icons.notes_rounded, size: 20),
                      SizedBox(width: 8),
                      Text('Edit Notes'),
                    ],
                  ),
                ),
                if (task.status != TaskStatus.pending)
                  const PopupMenuItem(
                    value: 'reset',
                    child: Row(
                      children: [
                        Icon(Icons.replay_rounded, size: 20),
                        SizedBox(width: 8),
                        Text('Reset to Pending'),
                      ],
                    ),
                  ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded,
                          size: 20, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleTaskAction(String action, TaskInstance task) {
    if (action == 'skip') {
      context.read<TasksBloc>().add(
            UpdateTaskStatusEvent(
              id: task.id,
              date: task.date,
              status: TaskStatus.skipped,
              notes: task.notes,
            ),
          );
    } else if (action == 'move') {
      context.read<TasksBloc>().add(
            MoveTaskToTomorrowEvent(
              id: task.id,
              date: task.date,
            ),
          );
    } else if (action == 'note') {
      _showNotesDialog(context, task);
    } else if (action == 'reset') {
      if (task.status == TaskStatus.completed) {
        _playOverlayAnimation(false);
      }
      context.read<TasksBloc>().add(
            UpdateTaskStatusEvent(
              id: task.id,
              date: task.date,
              status: TaskStatus.pending,
              notes: task.notes,
            ),
          );
    } else if (action == 'delete') {
      _showDeleteConfirmDialog(context, task);
    }
  }

  void _showDeleteConfirmDialog(BuildContext context, TaskInstance task) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Task'),
          content: const Text('Are you sure you want to delete this task?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (task.status == TaskStatus.completed) {
                  _playOverlayAnimation(false);
                }
                this.context.read<TasksBloc>().add(
                      DeleteTaskEvent(
                        id: task.id,
                        date: task.date,
                      ),
                    );
                Navigator.pop(context);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _showNotesDialog(BuildContext context, TaskInstance task) {
    final controller = TextEditingController(text: task.notes);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Task Notes'),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Enter notes or reflections...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                this.context.read<TasksBloc>().add(
                      UpdateTaskStatusEvent(
                        id: task.id,
                        date: task.date,
                        status: task.status,
                        notes: controller.text,
                      ),
                    );
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _selectDateFromCalendar(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _selectedDate) {
      _onDateSelected(picked);
    }
  }

  void _showStatsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          expand: false,
          builder: (context, scrollController) {
            return BlocBuilder<TasksBloc, TasksState>(
              builder: (context, state) {
                if (state is TasksLoaded) {
                  return ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(AppSpacing.screenPadding),
                    children: [
                      Text(
                        'Lifetime Stats',
                        style: context.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      // Loop all streaks
                      ...state.streaks.map((streak) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: PremiumCard(
                            child: Row(
                              children: [
                                Text(
                                  streak.category.toUpperCase(),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                const Spacer(),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                        'Current Streak: ${streak.currentStreak} 🔥'),
                                    Text(
                                        'Best Streak: ${streak.bestStreak} 🏆'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  );
                }
                return const Center(child: CircularProgressIndicator());
              },
            );
          },
        );
      },
    );
  }
}
