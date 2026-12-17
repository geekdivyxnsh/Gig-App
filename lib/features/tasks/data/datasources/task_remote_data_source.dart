import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:gig_task_manager/core/error/exceptions.dart';
import 'package:gig_task_manager/features/tasks/data/models/task_model.dart';

abstract interface class TaskRemoteDataSource {
  Stream<List<TaskModel>> watchTasks(String userId);

  Future<TaskModel> addTask(String userId, TaskModel task);

  Future<void> updateTask(String userId, TaskModel task);

  Future<void> deleteTask(String userId, String taskId);
}

/// Stores tasks at `users/{userId}/tasks/{taskId}`.
///
/// Firestore's offline persistence doubles as the local data store: reads are
/// served from the on-device cache and writes are applied locally first.
class FirestoreTaskDataSource implements TaskRemoteDataSource {
  FirestoreTaskDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  /// When offline, a write's Future only completes once the server
  /// acknowledges it — which may be much later. The write is already in the
  /// local cache (and the UI already shows it), so we stop waiting after a
  /// short time and let Firestore sync it in the background.
  static const _offlineWriteTimeout = Duration(seconds: 4);

  CollectionReference<Map<String, dynamic>> _tasks(String userId) =>
      _firestore.collection('users').doc(userId).collection('tasks');

  @override
  Stream<List<TaskModel>> watchTasks(String userId) {
    return _tasks(userId)
        .orderBy('dueDate')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(TaskModel.fromFirestore).toList())
        .handleError((Object error) {
      throw ServerException(_describe(error));
    });
  }

  @override
  Future<TaskModel> addTask(String userId, TaskModel task) async {
    final ref =
        task.isNew ? _tasks(userId).doc() : _tasks(userId).doc(task.id);
    await _write(ref.set(task.toFirestore()));
    return TaskModel.fromEntity(task.copyWith(id: ref.id));
  }

  @override
  Future<void> updateTask(String userId, TaskModel task) =>
      _write(_tasks(userId).doc(task.id).update(task.toFirestore()));

  @override
  Future<void> deleteTask(String userId, String taskId) =>
      _write(_tasks(userId).doc(taskId).delete());

  Future<void> _write(Future<void> operation) async {
    try {
      await operation.timeout(_offlineWriteTimeout);
    } on TimeoutException {
      // Queued offline; Firestore will sync it when the connection returns.
    } catch (error) {
      throw ServerException(_describe(error));
    }
  }

  static String _describe(Object error) {
    if (error is FirebaseException) {
      return switch (error.code) {
        'permission-denied' => "You don't have permission to do that.",
        'not-found' => 'This task no longer exists.',
        'unavailable' =>
          "You're offline. Changes will sync when you're back online.",
        _ => error.message ?? 'Something went wrong. Please try again.',
      };
    }
    return 'Something went wrong. Please try again.';
  }
}
