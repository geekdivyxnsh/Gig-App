import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gig_task_manager/core/theme/app_theme.dart';
import 'package:gig_task_manager/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:gig_task_manager/features/auth/presentation/pages/onboarding_page.dart';
import 'package:gig_task_manager/features/auth/presentation/pages/splash_page.dart';
import 'package:gig_task_manager/features/tasks/presentation/pages/home_page.dart';
import 'package:gig_task_manager/injection_container.dart';

class GigTasksApp extends StatelessWidget {
  const GigTasksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthBloc>()..add(const AuthSubscriptionRequested()),
      child: const _AppView(),
    );
  }
}

class _AppView extends StatefulWidget {
  const _AppView();

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  NavigatorState get _navigator => _navigatorKey.currentState!;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GigTasks',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      navigatorKey: _navigatorKey,
      // The auth session drives top-level navigation: whenever the user signs
      // in or out, the whole stack is replaced.
      builder: (context, child) => BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          switch (state.status) {
            case AuthStatus.authenticated:
              _navigator.pushAndRemoveUntil<void>(
                HomePage.route(),
                (_) => false,
              );
            case AuthStatus.unauthenticated:
              _navigator.pushAndRemoveUntil<void>(
                OnboardingPage.route(),
                (_) => false,
              );
            case AuthStatus.unknown:
              break;
          }
        },
        child: child,
      ),
      onGenerateRoute: (_) => SplashPage.route(),
    );
  }
}
