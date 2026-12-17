import 'package:equatable/equatable.dart';

/// What the worker rides. Each type comes with a sensible running cost.
enum VehicleType {
  petrolBike(defaultCostPerKm: 2.5),
  electric(defaultCostPerKm: 0.5),
  bicycle(defaultCostPerKm: 0);

  const VehicleType({required this.defaultCostPerKm});

  /// Typical fuel / charging + wear cost, in rupees per km.
  final double defaultCostPerKm;

  static VehicleType fromName(String? name) => VehicleType.values.firstWhere(
        (v) => v.name == name,
        orElse: () => VehicleType.petrolBike,
      );
}

/// The worker's settings for Real Earnings: running cost and daily goal.
class EarningsProfile extends Equatable {
  const EarningsProfile({
    required this.vehicle,
    required this.costPerKm,
    required this.dailyGoal,
    this.isSetUp = true,
  });

  /// Used until the worker saves their own settings.
  static const defaults = EarningsProfile(
    vehicle: VehicleType.petrolBike,
    costPerKm: 2.5,
    dailyGoal: 1000,
    isSetUp: false,
  );

  static const maxCostPerKm = 50.0;
  static const maxDailyGoal = 100000.0;

  final VehicleType vehicle;

  /// Running cost in rupees per km.
  final double costPerKm;

  /// Net amount the worker wants to make each day, in rupees. 0 = no goal.
  final double dailyGoal;

  /// False while the worker hasn't saved settings yet (defaults in use).
  final bool isSetUp;

  bool get hasGoal => dailyGoal > 0;

  EarningsProfile copyWith({
    VehicleType? vehicle,
    double? costPerKm,
    double? dailyGoal,
    bool? isSetUp,
  }) {
    return EarningsProfile(
      vehicle: vehicle ?? this.vehicle,
      costPerKm: costPerKm ?? this.costPerKm,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      isSetUp: isSetUp ?? this.isSetUp,
    );
  }

  @override
  List<Object?> get props => [vehicle, costPerKm, dailyGoal, isSetUp];
}
