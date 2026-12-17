import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gig_task_manager/core/theme/app_colors.dart';
import 'package:gig_task_manager/core/utils/snackbar_x.dart';
import 'package:gig_task_manager/core/widgets/common_widgets.dart';
import 'package:gig_task_manager/features/earnings/domain/entities/earnings_profile.dart';
import 'package:gig_task_manager/features/earnings/presentation/cubit/earnings_profile_cubit.dart';
import 'package:gig_task_manager/features/earnings/presentation/widgets/real_earnings_widgets.dart';

/// Opens the Real Earnings settings: vehicle, cost per km and daily goal.
Future<void> showEarningsSetupSheet(BuildContext context) {
  final cubit = context.read<EarningsProfileCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: const _EarningsSetupSheet(),
    ),
  );
}

class _EarningsSetupSheet extends StatefulWidget {
  const _EarningsSetupSheet();

  @override
  State<_EarningsSetupSheet> createState() => _EarningsSetupSheetState();
}

class _EarningsSetupSheetState extends State<_EarningsSetupSheet> {
  final _formKey = GlobalKey<FormState>();
  late VehicleType _vehicle;
  late final TextEditingController _cost;
  late final TextEditingController _goal;

  @override
  void initState() {
    super.initState();
    final profile = context.read<EarningsProfileCubit>().state.profile;
    _vehicle = profile.vehicle;
    _cost = TextEditingController(text: _text(profile.costPerKm));
    _goal = TextEditingController(text: _text(profile.dailyGoal));
  }

  @override
  void dispose() {
    _cost.dispose();
    _goal.dispose();
    super.dispose();
  }

  static String _text(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  static double? _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', ''));

  void _pickVehicle(VehicleType vehicle) {
    setState(() {
      _vehicle = vehicle;
      _cost.text = _text(vehicle.defaultCostPerKm);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = EarningsProfile(
      vehicle: _vehicle,
      costPerKm: _parse(_cost.text) ?? 0,
      dailyGoal: _parse(_goal.text) ?? 0,
    );
    final ok = await context.read<EarningsProfileCubit>().save(profile);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      context.showSnack('Real Earnings updated');
    }
  }

  String? _validate(String? value, double max) {
    final n = _parse(value ?? '');
    if ((value ?? '').trim().isEmpty) return 'Required';
    if (n == null || n < 0) return 'Enter a valid number';
    if (n > max) return 'Too high';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<EarningsProfileCubit>().state;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(22, 10, 22, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Icon(Icons.savings_rounded, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text(
                    'Real Earnings',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'We subtract your running cost from each payout, so you see '
                'what you actually keep and which jobs are worth it.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              LabeledField(
                label: 'Your vehicle',
                child: Row(
                  children: [
                    for (final vehicle in VehicleType.values) ...[
                      Expanded(
                        child: _VehicleOption(
                          vehicle: vehicle,
                          selected: vehicle == _vehicle,
                          onTap: () => _pickVehicle(vehicle),
                        ),
                      ),
                      if (vehicle != VehicleType.values.last)
                        const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: LabeledField(
                      label: 'Cost per km',
                      child: TextFormField(
                        controller: _cost,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                        ],
                        decoration: const InputDecoration(
                          prefixText: '₹ ',
                          suffixText: '/km',
                        ),
                        validator: (v) =>
                            _validate(v, EarningsProfile.maxCostPerKm),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LabeledField(
                      label: 'Daily goal (net)',
                      child: TextFormField(
                        controller: _goal,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9,]')),
                        ],
                        decoration: const InputDecoration(prefixText: '₹ '),
                        validator: (v) =>
                            _validate(v, EarningsProfile.maxDailyGoal),
                      ),
                    ),
                  ),
                ],
              ),
              const Text(
                'Tip: a petrol bike costs about ₹2–3 per km in fuel and '
                'upkeep. Set the goal to 0 to turn it off.',
                style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
              ),
              if (state.errorMessage != null) ...[
                const SizedBox(height: 10),
                Text(
                  state.errorMessage!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 12.5),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton(
                onPressed: state.isSaving ? null : _save,
                child: state.isSaving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VehicleOption extends StatelessWidget {
  const _VehicleOption({
    required this.vehicle,
    required this.selected,
    required this.onTap,
  });

  final VehicleType vehicle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: vehicle.label,
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.primarySoft : AppColors.inputFill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                Icon(vehicle.icon, color: color),
                const SizedBox(height: 4),
                Text(
                  vehicle.label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: color,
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

