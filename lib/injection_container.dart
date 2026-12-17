import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import 'package:gig_task_manager/features/earnings/data/datasources/earnings_profile_data_source.dart';
import 'package:gig_task_manager/features/earnings/data/repositories/earnings_profile_repository_impl.dart';
import 'package:gig_task_manager/features/earnings/domain/repositories/earnings_profile_repository.dart';
import 'package:gig_task_manager/features/earnings/domain/usecases/earnings_profile_usecases.dart';
import 'package:gig_task_manager/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:gig_task_manager/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:gig_task_manager/features/auth/domain/repositories/auth_repository.dart';
import 'package:gig_task_manager/features/auth/domain/usecases/send_password_reset.dart';
import 'package:gig_task_manager/features/auth/domain/usecases/sign_in.dart';
import 'package:gig_task_manager/features/auth/domain/usecases/sign_out.dart';
import 'package:gig_task_manager/features/auth/domain/usecases/sign_up.dart';
import 'package:gig_task_manager/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:gig_task_manager/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:gig_task_manager/features/auth/presentation/cubit/auth_form_cubit.dart';
import 'package:gig_task_manager/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:gig_task_manager/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:gig_task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/add_task.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/delete_task.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/toggle_task_completion.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/update_task.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/watch_tasks.dart';

/// Service locator. Wires every layer together: external SDKs -> data
/// sources -> repositories -> use cases -> blocs/cubits.
final sl = GetIt.instance;

void initDependencies() {
  // External
  sl
    ..registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance)
    ..registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  _initAuth();
  _initTasks();
  _initEarnings();
}

void _initEarnings() {
  sl
    // Data
    ..registerLazySingleton<EarningsProfileDataSource>(
      () => FirestoreEarningsProfileDataSource(sl()),
    )
    ..registerLazySingleton<EarningsProfileRepository>(
      () => EarningsProfileRepositoryImpl(sl()),
    )
    // Domain
    ..registerLazySingleton(() => WatchEarningsProfile(sl()))
    ..registerLazySingleton(() => SaveEarningsProfile(sl()));
  // EarningsProfileCubit needs the user's id, so HomePage creates it.
}

void _initAuth() {
  sl
    // Data
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => FirebaseAuthDataSource(sl()),
    )
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()))
    // Domain
    ..registerLazySingleton(() => SignIn(sl()))
    ..registerLazySingleton(() => SignUp(sl()))
    ..registerLazySingleton(() => SignOut(sl()))
    ..registerLazySingleton(() => SendPasswordReset(sl()))
    ..registerLazySingleton(() => WatchAuthState(sl()))
    // Presentation
    ..registerFactory(() => AuthBloc(watchAuthState: sl(), signOut: sl()))
    ..registerFactory(
      () => AuthFormCubit(
        signIn: sl(),
        signUp: sl(),
        sendPasswordReset: sl(),
      ),
    );
}

void _initTasks() {
  sl
    // Data
    ..registerLazySingleton<TaskRemoteDataSource>(
      () => FirestoreTaskDataSource(sl()),
    )
    ..registerLazySingleton<TaskRepository>(() => TaskRepositoryImpl(sl()))
    // Domain
    ..registerLazySingleton(() => WatchTasks(sl()))
    ..registerLazySingleton(() => AddTask(sl()))
    ..registerLazySingleton(() => UpdateTask(sl()))
    ..registerLazySingleton(() => DeleteTask(sl()))
    ..registerLazySingleton(() => ToggleTaskCompletion(sl()));
  // TaskListBloc / TaskEditorCubit need the signed-in user's id, so they are
  // created by their pages with use cases resolved from `sl`.
}
