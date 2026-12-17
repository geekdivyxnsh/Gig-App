import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' show Left, Right, unit;
import 'package:mocktail/mocktail.dart';

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_filter.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_priority.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/add_task.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/delete_task.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/task_params.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/toggle_task_completion.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/update_task.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/watch_tasks.dart';
import 'package:gig_task_manager/features/tasks/presentation/bloc/task_list_bloc.dart';
import 'package:gig_task_manager/features/tasks/presentation/utils/sample_jobs.dart';

import '../../../helpers/fixtures.dart';

class MockWatchTasks extends Mock implements WatchTasks {}

class MockAddTask extends Mock implements AddTask {}

class MockDeleteTask extends Mock implements DeleteTask {}

class MockToggleTaskCompletion extends Mock implements ToggleTaskCompletion {}

class MockUpdateTask extends Mock implements UpdateTask {}

void main() {
  late MockWatchTasks watchTasks;
  late MockAddTask addTask;
  late MockDeleteTask deleteTask;
  late MockToggleTaskCompletion toggle;
  late MockUpdateTask updateTask;

  final task = buildTask('t1', priority: TaskPriority.high);
  final otherTask = buildTask('t2', dueInDays: 2, priority: TaskPriority.low);

  setUpAll(() {
    registerFallbackValue(TaskParams(userId: 'u1', task: task));
    registerFallbackValue(const DeleteTaskParams(userId: 'u1', taskId: 'x'));
  });

  setUp(() {
    watchTasks = MockWatchTasks();
    addTask = MockAddTask();
    deleteTask = MockDeleteTask();
    toggle = MockToggleTaskCompletion();
    updateTask = MockUpdateTask();
  });

  TaskListBloc buildBloc() => TaskListBloc(
        userId: 'u1',
        watchTasks: watchTasks,
        addTask: addTask,
        deleteTask: deleteTask,
        toggleTaskCompletion: toggle,
        updateTask: updateTask,
      );

  group('subscription', () {
    blocTest<TaskListBloc, TaskListState>(
      'emits loading then the tasks from the stream',
      setUp: () => when(() => watchTasks('u1'))
          .thenAnswer((_) => Stream.value(Right([task, otherTask]))),
      build: buildBloc,
      act: (bloc) => bloc.add(const TaskListSubscriptionRequested()),
      expect: () => [
        const TaskListState(status: TaskListStatus.loading),
        TaskListState(
          status: TaskListStatus.success,
          tasks: [task, otherTask],
        ),
      ],
    );

    blocTest<TaskListBloc, TaskListState>(
      'emits failure with a message when loading fails',
      setUp: () => when(() => watchTasks('u1')).thenAnswer(
        (_) => Stream.value(const Left(ServerFailure('No connection'))),
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const TaskListSubscriptionRequested()),
      expect: () => [
        const TaskListState(status: TaskListStatus.loading),
        const TaskListState(
          status: TaskListStatus.failure,
          errorMessage: 'No connection',
        ),
      ],
    );
  });

  blocTest<TaskListBloc, TaskListState>(
    'filter change narrows visibleTasks',
    build: buildBloc,
    seed: () => TaskListState(
      status: TaskListStatus.success,
      tasks: [task, otherTask],
    ),
    act: (bloc) => bloc.add(
      const TaskListFilterChanged(TaskFilter(priorities: {TaskPriority.low})),
    ),
    verify: (bloc) => expect(bloc.state.visibleTasks, [otherTask]),
  );

  group('toggle completion', () {
    blocTest<TaskListBloc, TaskListState>(
      'updates optimistically and calls the use case',
      setUp: () => when(() => toggle(any()))
          .thenAnswer((_) async => Right(task.copyWith(isCompleted: true))),
      build: buildBloc,
      seed: () => TaskListState(status: TaskListStatus.success, tasks: [task]),
      act: (bloc) => bloc.add(TaskListCompletionToggled(task)),
      expect: () => [
        TaskListState(
          status: TaskListStatus.success,
          tasks: [task.copyWith(isCompleted: true)],
        ),
      ],
      verify: (_) => verify(() => toggle(any())).called(1),
    );

    blocTest<TaskListBloc, TaskListState>(
      'rolls back and reports the error on failure',
      setUp: () => when(() => toggle(any()))
          .thenAnswer((_) async => const Left(ServerFailure('Denied'))),
      build: buildBloc,
      seed: () => TaskListState(status: TaskListStatus.success, tasks: [task]),
      act: (bloc) => bloc.add(TaskListCompletionToggled(task)),
      expect: () => [
        TaskListState(
          status: TaskListStatus.success,
          tasks: [task.copyWith(isCompleted: true)],
        ),
        TaskListState(
          status: TaskListStatus.success,
          tasks: [task],
          errorMessage: 'Denied',
        ),
      ],
    );
  });

  group('delete', () {
    blocTest<TaskListBloc, TaskListState>(
      'removes the task and remembers it for undo',
      setUp: () => when(() => deleteTask(any()))
          .thenAnswer((_) async => const Right(unit)),
      build: buildBloc,
      seed: () => TaskListState(
        status: TaskListStatus.success,
        tasks: [task, otherTask],
      ),
      act: (bloc) => bloc.add(TaskListTaskDeleted(task)),
      expect: () => [
        TaskListState(
          status: TaskListStatus.success,
          tasks: [otherTask],
          lastDeletedTask: task,
        ),
      ],
    );

    blocTest<TaskListBloc, TaskListState>(
      'undo restores the deleted task',
      setUp: () =>
          when(() => addTask(any())).thenAnswer((_) async => Right(task)),
      build: buildBloc,
      seed: () => TaskListState(
        status: TaskListStatus.success,
        tasks: [otherTask],
        lastDeletedTask: task,
      ),
      act: (bloc) => bloc.add(const TaskListUndoDeletionRequested()),
      expect: () => [
        TaskListState(
          status: TaskListStatus.success,
          tasks: [otherTask, task],
        ),
      ],
      verify: (_) => verify(
        () => addTask(TaskParams(userId: 'u1', task: task)),
      ).called(1),
    );
  });

  group('rating', () {
    final done = task.copyWith(isCompleted: true);

    blocTest<TaskListBloc, TaskListState>(
      'saves the rating optimistically',
      setUp: () =>
          when(() => updateTask(any())).thenAnswer((_) async => const Right(unit)),
      build: buildBloc,
      seed: () => TaskListState(status: TaskListStatus.success, tasks: [done]),
      act: (bloc) => bloc.add(TaskListRatingChanged(done, 4)),
      expect: () => [
        TaskListState(
          status: TaskListStatus.success,
          tasks: [done.copyWith(rating: 4)],
        ),
      ],
      verify: (_) => verify(
        () => updateTask(TaskParams(userId: 'u1', task: done.copyWith(rating: 4))),
      ).called(1),
    );

    blocTest<TaskListBloc, TaskListState>(
      'rolls back the rating on failure',
      setUp: () => when(() => updateTask(any()))
          .thenAnswer((_) async => const Left(ServerFailure('Denied'))),
      build: buildBloc,
      seed: () => TaskListState(status: TaskListStatus.success, tasks: [done]),
      act: (bloc) => bloc.add(TaskListRatingChanged(done, 2)),
      expect: () => [
        TaskListState(
          status: TaskListStatus.success,
          tasks: [done.copyWith(rating: 2)],
        ),
        TaskListState(
          status: TaskListStatus.success,
          tasks: [done],
          errorMessage: 'Denied',
        ),
      ],
    );
  });

  group('sample jobs', () {
    final samples = buildSampleJobs(DateTime(2026, 12, 17, 9));

    test('cover today, tomorrow and later, with one finished job', () {
      expect(samples.every((t) => t.isNew), isTrue);
      expect(samples.where((t) => t.isCompleted), hasLength(1));
      expect(samples.map((t) => t.dueDate.day).toSet(),
          containsAll([17, 18, 20]));
    });

    blocTest<TaskListBloc, TaskListState>(
      'saves every sample job',
      setUp: () => when(() => addTask(any()))
          .thenAnswer((i) async => Right((i.positionalArguments.first as TaskParams).task)),
      build: buildBloc,
      act: (bloc) => bloc.add(TaskListSampleJobsRequested(samples)),
      expect: () => <TaskListState>[],
      verify: (_) => verify(() => addTask(any())).called(samples.length),
    );

    blocTest<TaskListBloc, TaskListState>(
      'shows an error if saving fails',
      setUp: () => when(() => addTask(any()))
          .thenAnswer((_) async => const Left(ServerFailure('Offline'))),
      build: buildBloc,
      act: (bloc) => bloc.add(TaskListSampleJobsRequested(samples)),
      expect: () => [const TaskListState(errorMessage: 'Offline')],
    );
  });
}
