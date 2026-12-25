import 'package:drift/drift.dart';

import '../features/advisor/domain/advisor_rules.dart';
import 'database.dart';

export 'database.dart' show Reason, Expense;

class AppSettings {
  const AppSettings({required this.advisorId, required this.onboardingDone});
  final String advisorId;
  final bool onboardingDone;
}

class NewCategory {
  const NewCategory(this.name, this.icon, this.share);
  final String name;
  final String icon;

  /// Başlangıç limitinin gelire oranı.
  final double share;
}

class CategoryMonth {
  const CategoryMonth({
    required this.id,
    required this.name,
    required this.icon,
    required this.limit,
    required this.spent,
    required this.lastSpent,
    required this.useCount,
    required this.expenses,
  });
  final int id;
  final String name;
  final String icon;
  final int? limit;
  final int spent;
  final int lastSpent;
  final int useCount;
  final List<Expense> expenses;

  Verdict get verdict => judge(spent: spent, limit: limit, lastSpent: lastSpent);
}

class MonthSnapshot {
  const MonthSnapshot({required this.monthId, required this.income, required this.categories});
  final String monthId;
  final int? income;
  final List<CategoryMonth> categories;

  int get spent => categories.fold(0, (sum, c) => sum + c.spent);

  /// En çok kullanılan önce; eşitlikte kart sırası.
  List<CategoryMonth> get byUsage {
    final indexed = categories.indexed.toList()
      ..sort((a, b) {
        final byCount = b.$2.useCount.compareTo(a.$2.useCount);
        return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
      });
    return [for (final item in indexed) item.$2];
  }

  CategoryMonth? byId(int id) => categories.where((c) => c.id == id).firstOrNull;

  int? get worstOverId =>
      worstOver(categories.map((c) => (id: c.id, spent: c.spent, limit: c.limit)));
}

String _two(int n) => n.toString().padLeft(2, '0');
String monthIdOf(DateTime d) => '${d.year}-${_two(d.month)}';
String dayIdOf(DateTime d) => '${monthIdOf(d)}-${_two(d.day)}';

class BudgetRepository {
  BudgetRepository(this._db);
  final AppDatabase _db;

  Future<AppSettings> loadSettings() async {
    final row = await _db.select(_db.settings).getSingleOrNull();
    return AppSettings(
      advisorId: row?.advisorId ?? '',
      onboardingDone: row?.onboardingDone ?? false,
    );
  }

  Future<void> completeOnboarding({
    required String advisorId,
    required int? income,
    required List<NewCategory> categories,
    required DateTime now,
  }) => _db.transaction(() async {
    if ((await loadSettings()).onboardingDone) return;
    final month = monthIdOf(now);
    await _db
        .into(_db.months)
        .insertOnConflictUpdate(MonthsCompanion.insert(id: month, income: Value(income)));
    for (final (i, category) in categories.indexed) {
      final id = await _db
          .into(_db.categories)
          .insert(CategoriesCompanion.insert(name: category.name, icon: category.icon, sort: i));
      final limit = defaultLimit(income, category.share);
      if (limit != null) {
        await _db
            .into(_db.limits)
            .insert(LimitsCompanion.insert(monthId: month, categoryId: id, amount: limit));
      }
    }
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(id: const Value(0), advisorId: advisorId, onboardingDone: true),
        );
  });

  /// Ay satırı yoksa önceki aydan gelir ve limitleri kopyalar.
  Future<void> _ensureMonth(String month) => _db.transaction(() async {
    final existing = await (_db.select(
      _db.months,
    )..where((m) => m.id.equals(month))).getSingleOrNull();
    if (existing != null) return;
    final previous =
        await (_db.select(_db.months)
              ..where((m) => m.id.isSmallerThanValue(month))
              ..orderBy([(m) => OrderingTerm.desc(m.id)])
              ..limit(1))
            .getSingleOrNull();
    await _db
        .into(_db.months)
        .insert(MonthsCompanion.insert(id: month, income: Value(previous?.income)));
    if (previous == null) return;
    final limits = await (_db.select(
      _db.limits,
    )..where((l) => l.monthId.equals(previous.id))).get();
    for (final limit in limits) {
      await _db.into(_db.limits).insert(limit.copyWith(monthId: month));
    }
  });

  Future<MonthSnapshot> loadMonth(DateTime now) async {
    final month = monthIdOf(now);
    final last = monthIdOf(DateTime(now.year, now.month - 1));
    await _ensureMonth(month);
    final row = await (_db.select(_db.months)..where((m) => m.id.equals(month))).getSingle();
    final categories =
        await (_db.select(_db.categories)
              ..where((c) => c.active.equals(true))
              ..orderBy([(c) => OrderingTerm.asc(c.sort)]))
            .get();
    final limits = {
      for (final l in await (_db.select(
        _db.limits,
      )..where((l) => l.monthId.equals(month))).get())
        l.categoryId: l.amount,
    };
    final expenses = await (_db.select(_db.expenses)
          ..orderBy([(e) => OrderingTerm.desc(e.id)]))
        .get();
    return MonthSnapshot(
      monthId: month,
      income: row.income,
      categories: [
        for (final c in categories)
          () {
            final all = expenses.where((e) => e.categoryId == c.id);
            final current = all.where((e) => e.spentOn.startsWith(month)).toList();
            return CategoryMonth(
              id: c.id,
              name: c.name,
              icon: c.icon,
              limit: limits[c.id],
              spent: current.fold(0, (sum, e) => sum + e.amount),
              lastSpent: all
                  .where((e) => e.spentOn.startsWith(last))
                  .fold(0, (sum, e) => sum + e.amount),
              useCount: all.length,
              expenses: current,
            );
          }(),
      ],
    );
  }

  Future<int> addExpense(int categoryId, int amount, DateTime now) {
    if (amount <= 0) throw ArgumentError.value(amount, 'amount');
    return _db
        .into(_db.expenses)
        .insert(
          ExpensesCompanion.insert(
            categoryId: categoryId,
            amount: amount,
            spentOn: dayIdOf(now),
            createdAt: now,
          ),
        );
  }

  Future<void> deleteExpense(int id) =>
      (_db.delete(_db.expenses)..where((e) => e.id.equals(id))).go();

  Future<void> setReason(int id, Reason reason) =>
      (_db.update(_db.expenses)..where((e) => e.id.equals(id))).write(
        ExpensesCompanion(reason: Value(reason)),
      );

  /// [amount] boşsa limit kaldırılır.
  Future<void> setLimit(int categoryId, int? amount, DateTime now) async {
    final month = monthIdOf(now);
    await _ensureMonth(month);
    if (amount == null) {
      await (_db.delete(
        _db.limits,
      )..where((l) => l.monthId.equals(month) & l.categoryId.equals(categoryId))).go();
    } else {
      await _db
          .into(_db.limits)
          .insertOnConflictUpdate(
            LimitsCompanion.insert(monthId: month, categoryId: categoryId, amount: amount),
          );
    }
  }

  /// Bu kalemin uyarısı bugün ilk kez isteniyorsa `true` döner ve işaretler.
  Future<bool> claimWarning(int categoryId, DateTime now) => _db.transaction(() async {
    final row = await _db.select(_db.settings).getSingleOrNull();
    if (row == null) return false;
    final parts = row.warned.split('|');
    final ids = parts.first == dayIdOf(now) ? parts.last.split(',') : <String>[];
    if (ids.contains('$categoryId')) return false;
    await _db
        .update(_db.settings)
        .write(
          SettingsCompanion(warned: Value('${dayIdOf(now)}|${[...ids, '$categoryId'].join(',')}')),
        );
    return true;
  });
}
