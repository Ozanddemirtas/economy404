import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

enum Reason { need, work, treat }

/// Tek satır (id = 0).
class Settings extends Table {
  IntColumn get id => integer()();
  TextColumn get advisorId => text()();
  BoolColumn get onboardingDone => boolean()();

  /// "2026-12-10|1,4": o gün uyarısı gösterilmiş kalemler.
  TextColumn get warned => text().withDefault(const Constant(''))();
  @override
  Set<Column> get primaryKey => {id};
}

class Months extends Table {
  TextColumn get id => text()();
  IntColumn get income => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CategoryRow')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get icon => text()();
  IntColumn get sort => integer()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

class Limits extends Table {
  TextColumn get monthId => text()();
  IntColumn get categoryId => integer()();
  IntColumn get amount => integer()();
  @override
  Set<Column> get primaryKey => {monthId, categoryId};
}

class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId => integer()();
  IntColumn get amount => integer()();
  TextColumn get reason => textEnum<Reason>().nullable()();

  /// Yerel gün, "2026-12-10".
  TextColumn get spentOn => text()();
  DateTimeColumn get createdAt => dateTime()();
}

@DriftDatabase(tables: [Settings, Months, Categories, Limits, Expenses])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'kuru',
              // Yedekten hariç tutulan klasör (bkz. AppDelegate.swift).
              native: const DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory),
            ),
      );

  @override
  int get schemaVersion => 1;
}
