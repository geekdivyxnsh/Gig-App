import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:gig_task_manager/core/error/exceptions.dart';
import 'package:gig_task_manager/features/earnings/data/models/earnings_profile_model.dart';
import 'package:gig_task_manager/features/earnings/domain/entities/earnings_profile.dart';

abstract interface class EarningsProfileDataSource {
  Stream<EarningsProfile> watchProfile(String userId);

  Future<void> saveProfile(String userId, EarningsProfile profile);
}

/// Stores Real Earnings settings at `users/{userId}/profile/earnings`.
/// Like tasks, it works offline thanks to Firestore's local cache.
class FirestoreEarningsProfileDataSource implements EarningsProfileDataSource {
  FirestoreEarningsProfileDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  /// Offline writes only complete once synced; the local cache already has
  /// them, so stop waiting after a short time (same as tasks).
  static const _offlineWriteTimeout = Duration(seconds: 4);

  DocumentReference<Map<String, dynamic>> _doc(String userId) => _firestore
      .collection('users')
      .doc(userId)
      .collection('profile')
      .doc('earnings');

  @override
  Stream<EarningsProfile> watchProfile(String userId) {
    return _doc(userId)
        .snapshots()
        .map((snapshot) => EarningsProfileModel.fromMap(snapshot.data()))
        .handleError((Object _) {
      throw const ServerException('Could not load your earnings settings.');
    });
  }

  @override
  Future<void> saveProfile(String userId, EarningsProfile profile) async {
    try {
      await _doc(userId)
          .set(EarningsProfileModel.toMap(profile))
          .timeout(_offlineWriteTimeout);
    } on TimeoutException {
      // Queued offline; Firestore will sync it when the connection returns.
    } catch (_) {
      throw const ServerException(
        'Could not save your settings. Please try again.',
      );
    }
  }
}
