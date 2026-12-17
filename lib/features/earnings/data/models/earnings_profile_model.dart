import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:gig_task_manager/features/earnings/domain/entities/earnings_profile.dart';

/// Firestore mapping for [EarningsProfile].
abstract final class EarningsProfileModel {
  /// A missing document means the worker hasn't set things up yet.
  static EarningsProfile fromMap(Map<String, dynamic>? data) {
    if (data == null) return EarningsProfile.defaults;
    final defaults = EarningsProfile.defaults;
    return EarningsProfile(
      vehicle: VehicleType.fromName(data['vehicle'] as String?),
      costPerKm: (data['costPerKm'] as num?)?.toDouble() ?? defaults.costPerKm,
      dailyGoal: (data['dailyGoal'] as num?)?.toDouble() ?? defaults.dailyGoal,
    );
  }

  static Map<String, dynamic> toMap(EarningsProfile profile) => {
        'vehicle': profile.vehicle.name,
        'costPerKm': profile.costPerKm,
        'dailyGoal': profile.dailyGoal,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
