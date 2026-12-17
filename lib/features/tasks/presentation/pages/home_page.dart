import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gig_task_manager/core/theme/app_colors.dart';
import 'package:gig_task_manager/core/utils/snackbar_x.dart';
import 'package:gig_task_manager/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:gig_task_manager/features/earnings/domain/entities/earnings_report.dart';
import 'package:gig_task_manager/features/earnings/presentation/cubit/earnings_profile_cubit.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';
import 'package:gig_task_manager/features/tasks/presentation/bloc/task_list_bloc.dart';
import 'package:gig_task_manager/features/tasks/presentation/pages/tabs/done_tab.dart';
import 'package:gig_task_manager/features/tasks/presentation/pages/tabs/payouts_tab.dart';
import 'package:gig_task_manager/features/tasks/presentation/pages/tabs/ratings_tab.dart';
import 'package:gig_task_manager/features/tasks/presentation/pages/tabs/upcoming_tab.dart';
import 'package:gig_task_manager/features/tasks/presentation/pages/task_editor_page.dart';
import 'package:gig_task_manager/injection_container.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const HomePage());

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc bloc) => bloc.state.user);
    // Briefly null while signing out, before navigation replaces this page.
    if (user == null) return const Scaffold();

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => TaskListBloc(
            userId: user.id,
            watchTasks: sl(),
            addTask: sl(),
            deleteTask: sl(),
            toggleTaskCompletion: sl(),
            updateTask: sl(),
          )..add(const TaskListSubscriptionRequested()),
        ),
        BlocProvider(
          create: (_) => EarningsProfileCubit(
            userId: user.id,
            watchProfile: sl(),
            saveProfile: sl(),
          )..subscribe(),
        ),
      ],
      child: Scaffold(
        body: BlocListener<TaskListBloc, TaskListState>(
          listenWhen: (p, c) =>
              c.errorMessage != null && p.errorMessage != c.errorMessage,
          listener: (context, state) =>
              context.showSnack(state.errorMessage!, isError: true),
          child: IndexedStack(
            index: _tab,
            children: [
              UpcomingTab(user: user),
              DoneTab(user: user),
              PayoutsTab(user: user),
              RatingsTab(user: user),
            ],
          ),
        ),
        floatingActionButton: _tab == 0 ? const _NewJobButton() : null,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.delivery_dining_outlined),
              selectedIcon: Icon(Icons.delivery_dining_rounded),
              label: 'Upcoming',
            ),
            NavigationDestination(
              icon: Icon(Icons.task_alt_outlined),
              selectedIcon: Icon(Icons.task_alt_rounded),
              label: 'Done',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(Icons.account_balance_wallet_rounded),
              label: 'Payouts',
            ),
            NavigationDestination(
              icon: Icon(Icons.star_outline_rounded),
              selectedIcon: Icon(Icons.star_rounded),
              label: 'Ratings',
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the editor and reports the outcome (with undo for deletes).
Future<void> openTaskEditor(BuildContext context, {Task? task}) async {
  final bloc = context.read<TaskListBloc>();
  final report = EarningsReport(
    bloc.state.tasks,
    profile: context.read<EarningsProfileCubit>().state.profile,
    now: DateTime.now(),
  );
  final result = await Navigator.of(context).push(
    TaskEditorPage.route(listBloc: bloc, task: task, earnings: report),
  );
  if (!context.mounted || result == null) return;

  switch (result) {
    case TaskEditorResult.created:
      context.showSnack('Job added');
    case TaskEditorResult.updated:
      context.showSnack('Job updated');
    case TaskEditorResult.deleted:
      showDeletedSnack(context);
  }
}

void showDeletedSnack(BuildContext context) {
  final bloc = context.read<TaskListBloc>();
  context.showSnack(
    'Job deleted',
    action: SnackBarAction(
      label: 'UNDO',
      textColor: AppColors.accentGold,
      onPressed: () => bloc.add(const TaskListUndoDeletionRequested()),
    ),
  );
}

class _NewJobButton extends StatelessWidget {
  const _NewJobButton();

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      tooltip: 'Add a new job',
      onPressed: () => openTaskEditor(context),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add job'),
    );
  }
}
