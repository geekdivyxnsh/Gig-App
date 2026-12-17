import 'package:flutter_test/flutter_test.dart';

import 'package:gig_task_manager/features/tasks/domain/entities/task_filter.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_priority.dart';

import '../../../helpers/fixtures.dart';

void main() {
  group('TaskFilter', () {
    final tasks = [
      buildTask('c', dueInDays: 3, priority: TaskPriority.low),
      buildTask('a', dueInDays: -1, priority: TaskPriority.high),
      buildTask('b', dueInDays: 1, isCompleted: true),
      buildTask('d', dueInDays: 1, priority: TaskPriority.high,
          title: 'Pick up parcel', description: 'Gate 4'),
    ];

    List<String> ids(TaskFilter filter) =>
        filter.apply(tasks).map((t) => t.id).toList();

    test('sorts by due date, earliest first; ties by higher priority', () {
      expect(ids(const TaskFilter()), ['a', 'd', 'b', 'c']);
    });

    test('filters by status', () {
      expect(
        ids(const TaskFilter(status: TaskStatusFilter.completed)),
        ['b'],
      );
      expect(
        ids(const TaskFilter(status: TaskStatusFilter.incomplete)),
        ['a', 'd', 'c'],
      );
    });

    test('filters by one or more priorities', () {
      expect(
        ids(const TaskFilter(priorities: {TaskPriority.high})),
        ['a', 'd'],
      );
      expect(
        ids(const TaskFilter(
          priorities: {TaskPriority.high, TaskPriority.low},
        )),
        ['a', 'd', 'c'],
      );
    });

    test('searches title and description, case-insensitively', () {
      expect(ids(const TaskFilter(query: 'PARCEL')), ['d']);
      expect(ids(const TaskFilter(query: 'gate')), ['d']);
    });

    test('combines status, priority and search', () {
      const filter = TaskFilter(
        status: TaskStatusFilter.incomplete,
        priorities: {TaskPriority.high},
        query: 'task',
      );
      expect(ids(filter), ['a']);
    });

    test('cleared() resets filters but keeps status and search query', () {
      const filter = TaskFilter(
        status: TaskStatusFilter.completed,
        priorities: {TaskPriority.low},
        query: 'x',
      );
      expect(
        filter.cleared(),
        const TaskFilter(status: TaskStatusFilter.completed, query: 'x'),
      );
      expect(filter.cleared().hasActiveFilters, isFalse);
    });
  });
}
