// Tasarımın ilk hâli. Çalıştırmak için: flutter run -t lib/main_eski.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import 'app/app.dart';
import 'data/budget_repository.dart';
import 'data/database.dart';
import 'features/advisor/advisor.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final services = GetIt.instance
    ..registerSingleton(AppDatabase())
    ..registerSingleton(BudgetRepository(GetIt.instance<AppDatabase>()));
  runApp(
    KuruApp(
      repository: services<BudgetRepository>(),
      advisors: await Advisor.load(rootBundle),
      clock: DateTime.now,
    ),
  );
}
