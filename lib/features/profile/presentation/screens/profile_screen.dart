import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/database/hive_service.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/backup_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../tasks/presentation/bloc/tasks_bloc.dart';
import '../../../expenses/presentation/bloc/expenses_bloc.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _dbSize = '0 KB';
  bool _remindersEnabled = false;

  @override
  void initState() {
    super.initState();
    _calculateDbSize();
    _loadReminderState();
  }

  void _loadReminderState() {
    setState(() {
      _remindersEnabled = HiveService.settingsBox
          .get('daily_reminders_enabled', defaultValue: false);
    });
  }

  Future<void> _calculateDbSize() async {
    try {
      final docDir = await getApplicationDocumentsDirectory();
      int totalSize = 0;
      final dir = Directory(docDir.path);
      if (await dir.exists()) {
        final files = dir.listSync(recursive: true);
        for (final file in files) {
          if (file is File &&
              (file.path.endsWith('.hive') || file.path.endsWith('.lock'))) {
            totalSize += await file.length();
          }
        }
      }

      if (totalSize < 1024) {
        setState(() => _dbSize = '$totalSize B');
      } else if (totalSize < 1024 * 1024) {
        setState(() => _dbSize = '${(totalSize / 1024).toStringAsFixed(1)} KB');
      } else {
        setState(() =>
            _dbSize = '${(totalSize / (1024 * 1024)).toStringAsFixed(1)} MB');
      }
    } catch (_) {
      setState(() => _dbSize = 'Unknown');
    }
  }

  int _getTotalTasksCompleted() {
    int count = 0;
    final box = HiveService.tasksBox;
    for (final key in box.keys) {
      final taskJson = box.get(key);
      if (taskJson is Map) {
        if (taskJson['status'] == 'completed') {
          count++;
        }
      }
    }
    return count;
  }

  int _getBestStreak() {
    int maxStreak = 0;
    final box = HiveService.streaksBox;
    for (final key in box.keys) {
      final streakJson = box.get(key);
      if (streakJson is Map) {
        final longest = streakJson['longestStreak'] ?? 0;
        if (longest > maxStreak) {
          maxStreak = longest;
        }
      }
    }
    return maxStreak;
  }

  int _getTotalExpensesLogged() {
    return HiveService.expensesBox.length;
  }

  double _getTotalSpent() {
    double total = 0.0;
    final box = HiveService.expensesBox;
    for (final key in box.keys) {
      final expenseJson = box.get(key);
      if (expenseJson is Map) {
        total += (expenseJson['amount'] as num?)?.toDouble() ?? 0.0;
      }
    }
    return total;
  }

  void _reloadAppData() {
    context.read<TasksBloc>().add(LoadTasks(DateTime.now()));
    context.read<ExpensesBloc>().add(LoadExpenses());
    _calculateDbSize();
    setState(() {});
  }

  Future<void> _toggleReminders(bool value) async {
    final messenger = ScaffoldMessenger.of(context);
    if (value) {
      final granted = await NotificationService.requestPermissions();
      if (granted) {
        await NotificationService.scheduleDailyReminder();
        await HiveService.settingsBox.put('daily_reminders_enabled', true);
        if (mounted) {
          setState(() => _remindersEnabled = true);
        }
        messenger.showSnackBar(
          const SnackBar(content: Text('Daily reminder scheduled at 9:00 PM')),
        );
      } else {
        messenger.showSnackBar(
          const SnackBar(content: Text('Notification permission denied')),
        );
      }
    } else {
      await NotificationService.cancelDailyReminder();
      await HiveService.settingsBox.put('daily_reminders_enabled', false);
      if (mounted) {
        setState(() => _remindersEnabled = false);
      }
      messenger.showSnackBar(
        const SnackBar(content: Text('Daily reminders cancelled')),
      );
    }
  }

  void _changeTheme(ThemeMode mode) {
    themeModeNotifier.value = mode;
    final String val;
    if (mode == ThemeMode.dark) {
      val = 'dark';
    } else if (mode == ThemeMode.light) {
      val = 'light';
    } else {
      val = 'system';
    }
    HiveService.settingsBox.put('theme_mode', val);
    setState(() {});
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('System Default'),
              trailing: themeModeNotifier.value == ThemeMode.system
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                _changeTheme(ThemeMode.system);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Light'),
              trailing: themeModeNotifier.value == ThemeMode.light
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                _changeTheme(ThemeMode.light);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Dark'),
              trailing: themeModeNotifier.value == ThemeMode.dark
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                _changeTheme(ThemeMode.dark);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showResetConfirmDialog() {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Reset All App Data',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        content: const Text(
          'This action is permanent and cannot be undone. All your custom tasks, streaks, history, and expenses will be completely wiped.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final nav = Navigator.of(dialogCtx);
              await HiveService.clearAll();
              await NotificationService.cancelDailyReminder();
              _changeTheme(ThemeMode.system);
              _reloadAppData();
              _loadReminderState();
              nav.pop();
              messenger.showSnackBar(
                const SnackBar(
                    content: Text('All local app data cleared successfully')),
              );
            },
            child: const Text('Reset Data',
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.simpleCurrency(decimalDigits: 2);
    final themeStr = themeModeNotifier.value == ThemeMode.system
        ? 'System Default'
        : (themeModeNotifier.value == ThemeMode.dark ? 'Dark' : 'Light');

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Text('Profile',
              style: context.textTheme.displayMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: AppSpacing.xl),

          // --- SECTION: GREETING & ACCOUNT CAP ---
          PremiumCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: context.colors.primary.withOpacity(0.1),
                  child: Text(
                    'OS',
                    style: context.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LifeOS User',
                        style: context.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Offline Personal System',
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: context.colors.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // --- SECTION: LIFETIME STATS ---
          const SectionHeader(title: 'Lifetime Stats'),
          Row(
            children: [
              Expanded(
                child: PremiumCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      Text(
                        '${_getTotalTasksCompleted()}',
                        style: context.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: context.colors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tasks Completed',
                        style: context.textTheme.labelMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: PremiumCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      Text(
                        '${_getBestStreak()} 🔥',
                        style: context.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Best Streak Days',
                        style: context.textTheme.labelMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: PremiumCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      Text(
                        '${_getTotalExpensesLogged()}',
                        style: context.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Expenses Logged',
                        style: context.textTheme.labelMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: PremiumCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      Text(
                        currencyFormat.format(_getTotalSpent()),
                        style: context.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: Colors.green,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Total Wallet Outflow',
                        style: context.textTheme.labelMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // --- SECTION: PREFERENCES & SETTINGS ---
          const SectionHeader(title: 'Preferences'),
          PremiumCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.palette_outlined,
                      color: context.colors.primary),
                  title: const Text('App Appearance',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(themeStr),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _showThemeDialog,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: Icon(Icons.notifications_active_outlined,
                      color: context.colors.primary),
                  title: const Text('Daily Reminders',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Remind me at 9:00 PM to log my day'),
                  value: _remindersEnabled,
                  onChanged: _toggleReminders,
                  activeColor: context.colors.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // --- SECTION: DATA MANAGEMENT ---
          const SectionHeader(title: 'Data & Security'),
          PremiumCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.cloud_upload_outlined,
                      color: context.colors.primary),
                  title: const Text('Backup Local Data',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle:
                      const Text('Export all tasks & expenses to JSON file'),
                  trailing: const Icon(Icons.share_rounded),
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      await BackupService.exportBackup();
                    } catch (e) {
                      messenger.showSnackBar(
                        SnackBar(content: Text('Backup failed: $e')),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.cloud_download_outlined,
                      color: context.colors.primary),
                  title: const Text('Restore Local Data',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Import database backup JSON payload'),
                  trailing: const Icon(Icons.folder_open_rounded),
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      final success = await BackupService.importBackup();
                      if (success) {
                        _reloadAppData();
                        messenger.showSnackBar(
                          const SnackBar(
                              content: Text('Backup restored successfully!')),
                        );
                      }
                    } catch (e) {
                      messenger.showSnackBar(
                        SnackBar(content: Text('Restore failed: $e')),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.storage_rounded,
                      color: context.colors.primary),
                  title: const Text('Database Footprint',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Local Hive storage footprint'),
                  trailing: Text(
                    _dbSize,
                    style: context.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  onTap: _calculateDbSize,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_forever_rounded,
                      color: Colors.red),
                  title: const Text('Reset All App Data',
                      style: TextStyle(
                          color: Colors.red, fontWeight: FontWeight.bold)),
                  subtitle: const Text(
                      'Permanently wipe all offline-first databases'),
                  onTap: _showResetConfirmDialog,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}
