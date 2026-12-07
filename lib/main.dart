import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'app.dart';
import 'services/firebase_auth_service.dart';
import 'services/sqlite_data_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await initializeDateFormatting();

  final prefs = await SharedPreferences.getInstance();

  final repository = SqliteDataRepository();
  await repository.initialize();

  runApp(
    MizaniaApp(
      prefs: prefs,
      authService: FirebaseAuthService(),
      repository: repository,
    ),
  );
}
