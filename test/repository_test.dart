import 'package:budgettrack/data/budget_repository.dart';
import 'package:budgettrack/data/database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late BudgetRepository repo;
  final dec = DateTime(2026, 12, 10);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = BudgetRepository(db);
  });
  tearDown(() => db.close());

  Future<void> onboard({int? income = 4500000}) => repo.completeOnboarding(
    advisorId: 'kiz',
    income: income,
    categories: const [NewCategory('Kira', 'rent', .355), NewCategory('Gıda', 'food', .2)],
    now: dec,
  );

  test('tanıtım bitmeden ayar yoktur, bitince yazılır', () async {
    expect((await repo.loadSettings()).onboardingDone, isFalse);
    await onboard();
    final settings = await repo.loadSettings();
    expect(settings.onboardingDone, isTrue);
    expect(settings.advisorId, 'kiz');
    final month = await repo.loadMonth(dec);
    expect(month.categories.map((c) => c.limit), [1600000, 900000]);
  });

  test('tanıtım iki kez bitirilirse kalem çoğalmaz', () async {
    await onboard();
    await onboard();
    expect((await repo.loadMonth(dec)).categories.length, 2);
  });

  test('maaş atlanırsa limit olmaz', () async {
    await onboard(income: null);
    final month = await repo.loadMonth(dec);
    expect(month.income, isNull);
    expect(month.categories.map((c) => c.limit), [null, null]);
  });

  test('yeni ayda gelir ve limit kopyalanır, harcama taşınmaz, geçen ay toplanır', () async {
    await onboard();
    final food = (await repo.loadMonth(dec)).categories[1].id;
    await repo.setLimit(food, 500000, dec);
    await repo.addExpense(food, 12000, dec);
    final feb = await repo.loadMonth(DateTime(2027, 1, 1));
    expect(feb.income, 4500000);
    expect(feb.categories[1].limit, 500000);
    expect(feb.categories[1].spent, 0);
    expect(feb.categories[1].lastSpent, 12000);
    expect((await repo.loadMonth(dec)).categories[1].spent, 12000);
  });

  test('hızlı ekleme sırası kullanım sayısına göredir, kartların sırası sabittir', () async {
    await onboard();
    final food = (await repo.loadMonth(dec)).categories[1].id;
    await repo.addExpense(food, 100, dec);
    final month = await repo.loadMonth(dec);
    expect(month.categories.map((c) => c.name), ['Kira', 'Gıda']);
    expect(month.byUsage.map((c) => c.name), ['Gıda', 'Kira']);
  });

  test('neden boş başlar, sonradan yazılır; silinen harcama düşer', () async {
    await onboard();
    final food = (await repo.loadMonth(dec)).categories[1].id;
    final id = await repo.addExpense(food, 100, dec);
    expect((await repo.loadMonth(dec)).categories[1].expenses.single.reason, isNull);
    await repo.setReason(id, Reason.treat);
    expect((await repo.loadMonth(dec)).categories[1].expenses.single.reason, Reason.treat);
    await repo.deleteExpense(id);
    expect((await repo.loadMonth(dec)).categories[1].spent, 0);
  });

  test('sıfır tutar kaydedilmez', () async {
    await onboard();
    final food = (await repo.loadMonth(dec)).categories[1].id;
    expect(() => repo.addExpense(food, 0, dec), throwsArgumentError);
  });

  test('aynı uyarı günde bir kez', () async {
    await onboard();
    expect(await repo.claimWarning(1, dec), isTrue);
    expect(await repo.claimWarning(1, dec), isFalse);
    expect(await repo.claimWarning(2, dec), isTrue);
    expect(await repo.claimWarning(1, DateTime(2026, 12, 11)), isTrue);
  });
}
