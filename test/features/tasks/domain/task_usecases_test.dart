import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' show Left, Right, unit;
import 'package:mocktail/mocktail.dart';

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/add_task.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/task_params.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/toggle_task_completion.dart';

import '../../../helpers/fixtures.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late MockTaskRepository repository;

  setUpAll(() => registerFallbackValue(buildTask('fallback')));

  setUp(() => repository = MockTaskRepository());

  group('AddTask', () {
    test('rejects a blank title without calling the repository', () async {
      final result = await AddTask(repository)(
        TaskParams(userId: 'u1', task: buildTask('', title: '   ')),
      );

      expect(result, const Left(ValidationFailure('Title is required')));
      verifyZeroInteractions(repository);
    });

    test('saves a valid task', () async {
      final task = buildTask('');
      final saved = task.copyWith(id: 'new-id');
      when(() => repository.addTask('u1', task))
          .thenAnswer((_) async => Right(saved));

      final result =
          await AddTask(repository)(TaskParams(userId: 'u1', task: task));

      expect(result, Right(saved));
    });
  });

  group('ToggleTaskCompletion', () {
    test('saves the flipped task and returns it', () async {
      final task = buildTask('t1');
      final toggled = task.copyWith(isCompleted: true);
      when(() => repository.updateTask(any(), any()))
          .thenAnswer((_) async => const Right(unit));

      final result = await ToggleTaskCompletion(repository)(
        TaskParams(userId: 'u1', task: task),
      );

      expect(result, Right(toggled));
      verify(() => repository.updateTask('u1', toggled)).called(1);
    });

    test('returns the failure when saving fails', () async {
      when(() => repository.updateTask(any(), any()))
          .thenAnswer((_) async => const Left(ServerFailure('offline')));

      final result = await ToggleTaskCompletion(repository)(
        TaskParams(userId: 'u1', task: buildTask('t1')),
      );

      expect(result, const Left(ServerFailure('offline')));
    });
  });
}
