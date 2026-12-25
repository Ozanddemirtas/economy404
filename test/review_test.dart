import 'dart:io';

import 'package:budgettrack/app/app.dart';
import 'package:budgettrack/data/budget_repository.dart';
import 'package:budgettrack/data/database.dart';
import 'package:budgettrack/features/advisor/advisor.dart';
import 'package:budgettrack/features/advisor/domain/advisor_rules.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late BudgetRepository repo;
  late DateTime now;
  final advisors = Advisor.parseList(File('assets/danisman/danismanlar.json').readAsStringSync());

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = BudgetRepository(db);
    now = DateTime(2026, 12, 10, 12);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 14; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, {Size size = const Size(400, 860), double textScale = 1}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.localeTestValue = const Locale('tr', 'TR');
    tester.platformDispatcher.localesTestValue = const [Locale('tr', 'TR')];
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(KuruApp(repository: repo, advisors: advisors, clock: () => now));
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
    await db.close();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> doubleTap(WidgetTester tester, Finder finder, [int gap = 120]) async {
    final at = tester.getCenter(finder);
    await tester.tapAt(at);
    await tester.pump(Duration(milliseconds: gap));
    await tester.tapAt(at);
    await settle(tester);
  }

  Future<List<CategoryMonth>> onboard({int extra = 0}) async {
    await repo.completeOnboarding(
      advisorId: 'kiz',
      income: 4500000,
      categories: [
        const NewCategory('Kira', 'rent', .355),
        const NewCategory('Gıda', 'food', .2),
        for (var i = 0; i < extra; i++) NewCategory('Kalem $i', 'other', .03),
      ],
      now: now,
    );
    return (await repo.loadMonth(now)).categories;
  }

  Future<void> quickAdd(WidgetTester tester, String digits, String category) async {
    await tap(tester, find.byKey(const Key('add')));
    for (final digit in digits.split('')) {
      await tap(tester, find.byKey(Key('key-$digit')));
    }
    await tap(tester, find.byKey(Key('pick-$category')));
  }

  testWidgets('limiti kaydete çift dokunmak uygulamayı boşaltmaz', (tester) async {
    await onboard();
    await open(tester);
    await tap(tester, find.text('Gıda'));
    final save = tester.getCenter(find.text('Limiti kaydet'));
    await tester.tapAt(save);
    await tester.tapAt(save);
    await settle(tester);
    expect(find.byKey(const Key('add')), findsOneWidget);
    await close(tester);
  });

  testWidgets('Sil düğmesine çift dokunmak tek harcama siler', (tester) async {
    final food = (await onboard())[1].id;
    for (var i = 1; i <= 14; i++) {
      await repo.addExpense(food, i * 100, now);
    }
    await open(tester);
    await tap(tester, find.text('Gıda'));
    await doubleTap(tester, find.text('Sil').first);
    expect((await repo.loadMonth(now)).categories[1].expenses.length, 13);
    await close(tester);
  });

  testWidgets('tanıtımda çift dokunma adım atlamaz, geri dönülebilir', (tester) async {
    await open(tester);
    await tap(tester, find.byKey(const Key('advisor-kiz')));
    await doubleTap(tester, find.byKey(const Key('next')));
    expect(find.text('Hadi başlayalım'), findsOneWidget);
    await doubleTap(tester, find.text('Hadi başlayalım'));
    expect(find.byKey(const Key('salary')), findsOneWidget);
    await doubleTap(tester, find.text('Şimdilik geç'));
    expect(find.text('Hazırım'), findsOneWidget);
    await tap(tester, find.byKey(const Key('back')));
    expect(find.byKey(const Key('salary')), findsOneWidget);
    await close(tester);
  });

  testWidgets('aynı adlı kalem eklenmez; yazılıp Ekle denmeyen kalem kaybolmaz', (tester) async {
    await open(tester);
    await tap(tester, find.byKey(const Key('advisor-kiz')));
    await tap(tester, find.byKey(const Key('next')));
    await tap(tester, find.text('Hadi başlayalım'));
    await tap(tester, find.text('Şimdilik geç'));
    await tester.enterText(find.byType(TextField), 'gıda');
    await tap(tester, find.text('Ekle'));
    await tester.enterText(find.byType(TextField), 'Kedi maması');
    await tap(tester, find.text('Hazırım'));
    final names = (await repo.loadMonth(now)).categories.map((c) => c.name).toList();
    expect(names.length, 9);
    expect(names.last, 'Kedi maması');
    await close(tester);
  });

  testWidgets('uygulamaya yeni ayda dönülünce ay yenilenir', (tester) async {
    final food = (await onboard())[1].id;
    await repo.addExpense(food, 50000, now);
    await open(tester);
    now = DateTime(2027, 1, 2, 9);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
    expect(find.text('Ocak 2027'), findsOneWidget);
    expect(find.text('45.000 TL'), findsOneWidget);
    await close(tester);
  });

  testWidgets('harcama silinince danışman eski rakamı ve soruyu bırakır', (tester) async {
    await onboard();
    await open(tester);
    await quickAdd(tester, '500', 'Gıda');
    await tap(tester, find.text('Gıda').first);
    await tap(tester, find.text('Sil'));
    await tap(tester, find.text('Kapat'));
    expect(find.text('Yazdım! Bu neydi?'), findsNothing);
    await tester.pump(const Duration(seconds: 8));
    expect(find.textContaining('daha var'), findsNothing);
    await close(tester);
  });

  testWidgets('kayıtta gösterilen uyarı aynı gün açılışta tekrarlanmaz', (tester) async {
    await onboard();
    await open(tester);
    await quickAdd(tester, '9500', 'Gıda');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
    await open(tester);
    expect(find.textContaining('Pat pat!'), findsNothing);
    await close(tester);
  });

  void expectQuestionVisible(WidgetTester tester) {
    final list = tester.getRect(find.byType(SingleChildScrollView).first);
    final question = tester.getRect(find.text('Yazdım! Bu neydi?'));
    expect(question.top, greaterThanOrEqualTo(list.top));
    expect(question.bottom, lessThanOrEqualTo(list.bottom));
  }

  testWidgets('küçük ekranda neden sorusu görünür', (tester) async {
    await onboard();
    await open(tester, size: const Size(320, 568));
    await quickAdd(tester, '50', 'Gıda');
    expectQuestionVisible(tester);
    await close(tester);
  });

  testWidgets('aynı kaleme ikinci kayıtta soru yine ekrana gelir', (tester) async {
    await onboard(extra: 6);
    await open(tester, size: const Size(360, 640));
    await quickAdd(tester, '50', 'Kira');
    await tester.pump(const Duration(seconds: 10));
    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -400));
    await settle(tester);
    await quickAdd(tester, '20', 'Kira');
    expectQuestionVisible(tester);
    await close(tester);
  });

  testWidgets('alt çubuklu telefonda son kalem çubuğun üstünde kalır', (tester) async {
    await onboard();
    tester.view.padding = const FakeViewPadding(bottom: 48);
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    await open(tester);
    await tap(tester, find.byKey(const Key('add')));
    expect(tester.getRect(find.byKey(const Key('pick-Gıda'))).bottom, lessThanOrEqualTo(860 - 48));
    await close(tester);
  });

  testWidgets('büyük yazı ve büyük tutarda üst bölüm taşmaz', (tester) async {
    final food = (await onboard())[1].id;
    await repo.addExpense(food, 99999999999, now);
    await open(tester, size: const Size(320, 568), textScale: 2);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  test('düşük gelirde başlangıç limiti sıfıra yuvarlanmaz', () {
    expect(defaultLimit(120000, .03), 3600);
    expect(defaultLimit(80000, .06), 4800);
    expect(defaultLimit(4500000, .355), 1600000);
    expect(defaultLimit(100, .03), isNull);
  });
}
