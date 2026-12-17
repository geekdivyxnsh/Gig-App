import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gig_task_manager/features/tasks/domain/entities/task_priority.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/task_tile.dart';

import 'helpers/fixtures.dart';

void main() {
  Widget wrap(Widget child) =>
      MaterialApp(home: Scaffold(body: ListView(children: [child])));

  testWidgets('TaskTile shows title, priority and reacts to taps',
      (tester) async {
    var toggled = 0;
    var tapped = 0;
    final task = buildTask(
      't1',
      title: 'Deliver order #1042',
      priority: TaskPriority.high,
      dueInDays: 365,
    );

    await tester.pumpWidget(
      wrap(
        TaskTile(
          task: task,
          onToggle: () => toggled++,
          onTap: () => tapped++,
          onDelete: () {},
        ),
      ),
    );

    expect(find.text('Deliver order #1042'), findsOneWidget);
    expect(find.text('High'), findsOneWidget);

    await tester.tap(find.byType(CompletionCheck));
    expect(toggled, 1);

    await tester.tap(find.text('Deliver order #1042'));
    expect(tapped, 1);
  });

  testWidgets('swiping a TaskTile left calls onDelete', (tester) async {
    var deleted = false;
    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (context, setState) => deleted
              ? const SizedBox.shrink()
              : TaskTile(
                  task: buildTask('t1', dueInDays: 365),
                  onToggle: () {},
                  onTap: () {},
                  onDelete: () => setState(() => deleted = true),
                ),
        ),
      ),
    );

    await tester.drag(find.byType(Dismissible), const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(deleted, isTrue);
    expect(find.byType(TaskTile), findsNothing);
  });
}
