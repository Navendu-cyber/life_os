import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/tasks/data/datasources/tasks_local_datasource.dart';
import 'features/tasks/domain/repositories/tasks_repository.dart';
import 'features/tasks/data/repositories/tasks_repository_impl.dart';
import 'features/tasks/presentation/bloc/tasks_bloc.dart';
import 'features/expenses/data/datasources/expenses_local_datasource.dart';
import 'features/expenses/domain/repositories/expenses_repository.dart';
import 'features/expenses/data/repositories/expenses_repository_impl.dart';
import 'features/expenses/presentation/bloc/expenses_bloc.dart';

final ValueNotifier<ThemeMode> themeModeNotifier =
    ValueNotifier(ThemeMode.system);

class LifeOSApp extends StatelessWidget {
  const LifeOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    final tasksDataSource = TasksLocalDataSource();
    final tasksRepository = TasksRepositoryImpl(localDataSource: tasksDataSource);
    final expensesDataSource = ExpensesLocalDataSource();
    final expensesRepository = ExpensesRepositoryImpl(localDataSource: expensesDataSource);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TasksRepository>(
          create: (context) => tasksRepository,
        ),
        RepositoryProvider<ExpensesRepository>(
          create: (context) => expensesRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<TasksBloc>(
            create: (context) => TasksBloc(repository: tasksRepository)
              ..add(LoadTasks(DateTime.now())),
          ),
          BlocProvider<ExpensesBloc>(
            create: (context) => ExpensesBloc(repository: expensesRepository)
              ..add(LoadExpenses()),
          ),
        ],
        child: ValueListenableBuilder<ThemeMode>(
          valueListenable: themeModeNotifier,
          builder: (context, themeMode, _) {
            return MaterialApp.router(
              title: 'LifeOS',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              routerConfig: appRouter,
            );
          },
        ),
      ),
    );
  }
}
