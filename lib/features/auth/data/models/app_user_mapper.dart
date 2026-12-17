import 'package:firebase_auth/firebase_auth.dart';

import 'package:gig_task_manager/features/auth/domain/entities/app_user.dart';

extension FirebaseUserMapper on User {
  AppUser toAppUser() =>
      AppUser(id: uid, email: email ?? '', displayName: displayName);
}
