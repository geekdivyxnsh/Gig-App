import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gig_task_manager/app.dart';
import 'package:gig_task_manager/core/bloc/app_bloc_observer.dart';
import 'package:gig_task_manager/firebase_options.dart';
import 'package:gig_task_manager/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Local data storage: Firestore keeps a persistent on-device cache, so tasks
  // load instantly, work offline and sync automatically when back online.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  initDependencies();

  if (kDebugMode) Bloc.observer = AppBlocObserver();

  runApp(const GigTasksApp());
}
