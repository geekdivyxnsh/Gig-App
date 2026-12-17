import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gig_task_manager/core/theme/app_colors.dart';
import 'package:gig_task_manager/core/utils/date_x.dart';
import 'package:gig_task_manager/core/utils/snackbar_x.dart';
import 'package:gig_task_manager/core/utils/validators.dart';
import 'package:gig_task_manager/core/widgets/common_widgets.dart';
import 'package:gig_task_manager/features/earnings/domain/entities/earnings_report.dart';
import 'package:gig_task_manager/features/earnings/presentation/widgets/real_earnings_widgets.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/gig_platform.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_priority.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/task_validation.dart';
import 'package:gig_task_manager/features/tasks/presentation/bloc/task_list_bloc.dart';
import 'package:gig_task_manager/features/tasks/presentation/cubit/task_editor_cubit.dart';
import 'package:gig_task_manager/features/tasks/presentation/utils/task_ui.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/gig_widgets.dart';
import 'package:gig_task_manager/core/presentation/submission_status.dart';
import 'package:gig_task_manager/injection_container.dart';

enum TaskEditorResult { created, updated, deleted }

/// Create a new task, or view / edit / delete an existing one.
class TaskEditorPage extends StatelessWidget {
  const TaskEditorPage({super.key, this.task, this.earnings});

  final Task? task;

  /// Used for the live "you'll keep" preview; hidden when null.
  final EarningsReport? earnings;

  static Route<TaskEditorResult> route({
    required TaskListBloc listBloc,
    Task? task,
    EarningsReport? earnings,
  }) {
    return MaterialPageRoute<TaskEditorResult>(
      fullscreenDialog: task == null,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: listBloc),
          BlocProvider(
            create: (_) => TaskEditorCubit(
              userId: listBloc.userId,
              addTask: sl(),
              updateTask: sl(),
              initialTask: task,
            ),
          ),
        ],
        child: TaskEditorPage(task: task, earnings: earnings),
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      _TaskEditorView(task: task, earnings: earnings);
}

class _TaskEditorView extends StatefulWidget {
  const _TaskEditorView({this.task, this.earnings});

  final Task? task;
  final EarningsReport? earnings;

  @override
  State<_TaskEditorView> createState() => _TaskEditorViewState();
}

class _TaskEditorViewState extends State<_TaskEditorView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _payoutController;
  late final TextEditingController _distanceController;
  late DateTime _dueDate;
  late TaskPriority _priority;
  late bool _isCompleted;
  late GigPlatform _platform;
  late int _rating;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _titleController = TextEditingController(text: task?.title);
    _descriptionController = TextEditingController(text: task?.description);
    _payoutController = TextEditingController(text: _numberText(task?.payout));
    _distanceController =
        TextEditingController(text: _numberText(task?.distanceKm));
    // Rebuild the net-earnings preview as the numbers change.
    _payoutController.addListener(_onAmountsChanged);
    _distanceController.addListener(_onAmountsChanged);
    _dueDate = task?.dueDate ?? _defaultDueDate();
    _priority = task?.priority ?? TaskPriority.medium;
    _isCompleted = task?.isCompleted ?? false;
    _platform = task?.platform ?? GigPlatform.blinkit;
    _rating = task?.rating ?? 0;
  }

  void _onAmountsChanged() => setState(() {});

  /// What this job would really be worth, using the worker's Real Earnings
  /// settings. Null until they're set up or while there's no payout.
  JobValue? _netPreview() {
    final report = widget.earnings;
    if (report == null || !report.profile.isSetUp) return null;
    final payout = _parseNumber(_payoutController.text);
    if (payout <= 0) return null;
    final draft = Task(
      id: '',
      title: '',
      dueDate: _dueDate,
      createdAt: DateTime.now(),
      payout: payout,
      distanceKm: _parseNumber(_distanceController.text),
    );
    return report.valueOf(draft);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _payoutController.dispose();
    _distanceController.dispose();
    super.dispose();
  }

  /// "120" for 120.0, "2.5" for 2.5, empty for 0 / null.
  static String _numberText(double? value) {
    if (value == null || value == 0) return '';
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }

  static double _parseNumber(String text) =>
      double.tryParse(text.trim().replaceAll(',', '')) ?? 0;

  static String? Function(String?) _numberValidator(double max, String unit) {
    return (value) {
      final text = value?.trim().replaceAll(',', '') ?? '';
      if (text.isEmpty) return null;
      final n = double.tryParse(text);
      if (n == null || n < 0) return 'Enter a valid number';
      if (n > max) return 'Max ${max.toInt()} $unit';
      return null;
    };
  }

  /// Next full hour.
  static DateTime _defaultDueDate() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, now.hour + 1);
  }

  Future<void> _pickDueDate() async {
    final today = DateTime.now().dateOnly;
    final firstDate =
        _dueDate.isBefore(today) ? _dueDate.dateOnly : today;

    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: firstDate,
      lastDate: DateTime(today.year + 5, 12, 31),
      helpText: 'Due date',
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueDate),
      helpText: 'Due time',
    );
    if (!mounted) return;

    setState(() {
      _dueDate = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? _dueDate.hour,
        time?.minute ?? _dueDate.minute,
      );
    });
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<TaskEditorCubit>().save(
          title: _titleController.text,
          description: _descriptionController.text,
          dueDate: _dueDate,
          priority: _priority,
          isCompleted: _isCompleted,
          platform: _platform,
          payout: _parseNumber(_payoutController.text),
          distanceKm: _parseNumber(_distanceController.text),
          rating: _rating,
        );
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete job?'),
        content: const Text('You can undo this right after deleting.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    context.read<TaskListBloc>().add(TaskListTaskDeleted(widget.task!));
    Navigator.of(context).pop(TaskEditorResult.deleted);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TaskEditorCubit, TaskEditorState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        switch (state.status) {
          case SubmissionStatus.success:
            Navigator.of(context).pop(
              _isEditing ? TaskEditorResult.updated : TaskEditorResult.created,
            );
          case SubmissionStatus.failure:
            context.showSnack(
              state.errorMessage ?? 'Could not save the job.',
              isError: true,
            );
          case SubmissionStatus.initial:
          case SubmissionStatus.submitting:
            break;
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(_isEditing ? 'Edit job' : 'New job'),
            actions: [
              if (_isEditing)
                IconButton(
                  tooltip: 'Delete job',
                  onPressed: state.status.isSubmitting ? null : _delete,
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: AppColors.danger),
                ),
            ],
          ),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  MaxWidthBox(
                    maxWidth: 560,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LabeledField(
                          label: 'Platform',
                          child: _PlatformSelector(
                            selected: _platform,
                            onChanged: (p) => setState(() => _platform = p),
                          ),
                        ),
                        LabeledField(
                          label: 'Title',
                          child: TextFormField(
                            controller: _titleController,
                            autofocus: !_isEditing,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.next,
                            maxLength: TaskValidation.maxTitleLength,
                            decoration: const InputDecoration(
                              hintText: 'e.g. Deliver order #1042',
                              counterText: '',
                            ),
                            validator: (v) =>
                                Validators.notEmpty(v, field: 'Title'),
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: LabeledField(
                                label: 'Payout',
                                child: TextFormField(
                                  controller: _payoutController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    hintText: '0',
                                    prefixText: '₹ ',
                                    prefixIcon: Icon(
                                        Icons.account_balance_wallet_outlined,
                                        size: 20,
                                        color: AppColors.primary),
                                  ),
                                  validator: _numberValidator(
                                      TaskValidation.maxPayout, 'rupees'),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: LabeledField(
                                label: 'Distance',
                                child: TextFormField(
                                  controller: _distanceController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    hintText: '0',
                                    suffixText: 'km',
                                    prefixIcon: Icon(Icons.near_me_outlined,
                                        size: 20, color: AppColors.primary),
                                  ),
                                  validator: _numberValidator(
                                      TaskValidation.maxDistanceKm, 'km'),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_netPreview() case final value?)
                          NetPreview(value: value),
                        LabeledField(
                          label: 'Description',
                          child: TextFormField(
                            controller: _descriptionController,
                            textCapitalization: TextCapitalization.sentences,
                            minLines: 3,
                            maxLines: 6,
                            maxLength: TaskValidation.maxDescriptionLength,
                            decoration: const InputDecoration(
                              hintText: 'Pickup store, drop address, notes…',
                            ),
                          ),
                        ),
                        LabeledField(
                          label: 'Due date',
                          child: _DueDateField(
                            dueDate: _dueDate,
                            onTap: _pickDueDate,
                          ),
                        ),
                        LabeledField(
                          label: 'Priority',
                          child: _PrioritySelector(
                            selected: _priority,
                            onChanged: (p) => setState(() => _priority = p),
                          ),
                        ),
                        if (_isEditing)
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: AppColors.inputFill,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: SwitchListTile(
                              value: _isCompleted,
                              onChanged: (v) =>
                                  setState(() => _isCompleted = v),
                              title: const Text(
                                'Mark as done',
                                style: TextStyle(fontSize: 14),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        if (_isEditing && _isCompleted)
                          LabeledField(
                            label: 'How did it go?',
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: StarRating(
                                rating: _rating.toDouble(),
                                size: 32,
                                onChanged: (r) => setState(() => _rating = r),
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),
                        LoadingButton(
                          label: _isEditing ? 'Save changes' : 'Add job',
                          isLoading: state.status.isSubmitting,
                          onPressed: _save,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DueDateField extends StatelessWidget {
  const _DueDateField({required this.dueDate, required this.onTap});

  final DateTime dueDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isPast = dueDate.isBefore(DateTime.now());
    return Material(
      color: AppColors.inputFill,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              const Icon(Icons.event_rounded,
                  size: 20, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  DateFormats.friendly(dueDate),
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              if (isPast)
                const Padding(
                  padding: EdgeInsets.only(right: 6),
                  child: Text(
                    'In the past',
                    style: TextStyle(fontSize: 12, color: AppColors.danger),
                  ),
                ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlatformSelector extends StatelessWidget {
  const _PlatformSelector({required this.selected, required this.onChanged});

  final GigPlatform selected;
  final ValueChanged<GigPlatform> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final platform in GigPlatform.values)
          _PlatformOption(
            platform: platform,
            selected: platform == selected,
            onTap: () => onChanged(platform),
          ),
      ],
    );
  }
}

class _PlatformOption extends StatelessWidget {
  const _PlatformOption({
    required this.platform,
    required this.selected,
    required this.onTap,
  });

  final GigPlatform platform;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = platform.color;
    return Semantics(
      button: true,
      selected: selected,
      label: platform.label,
      excludeSemantics: true,
      child: Material(
        color: selected ? platform.tint : AppColors.inputFill,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? color : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  platform.icon,
                  size: 18,
                  color: selected ? color : AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  platform.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? color : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PrioritySelector extends StatelessWidget {
  const _PrioritySelector({required this.selected, required this.onChanged});

  final TaskPriority selected;
  final ValueChanged<TaskPriority> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final priority in TaskPriority.values) ...[
          if (priority != TaskPriority.values.first) const SizedBox(width: 10),
          Expanded(
            child: _PriorityOption(
              priority: priority,
              selected: priority == selected,
              onTap: () => onChanged(priority),
            ),
          ),
        ],
      ],
    );
  }
}

class _PriorityOption extends StatelessWidget {
  const _PriorityOption({
    required this.priority,
    required this.selected,
    required this.onTap,
  });

  final TaskPriority priority;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = priority.color;
    return Semantics(
      button: true,
      selected: selected,
      label: '${priority.label} priority',
      excludeSemantics: true,
      child: Material(
        color: selected ? color.withValues(alpha: 0.14) : AppColors.inputFill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? color : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Icon(
                  Icons.flag_rounded,
                  color: selected ? color : AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(height: 4),
                Text(
                  priority.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? color : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
