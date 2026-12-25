import 'dart:io';

import 'package:budgettrack/app/app.dart';
import 'package:budgettrack/data/budget_repository.dart';
import 'package:budgettrack/data/database.dart';
import 'package:budgettrack/features/advisor/advisor.dart';
import 'package:budgettrack/features/advisor/speech_bubble.dart';
import 'package:budgettrack/features/home/advisor_pet.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Her test kendi bellek veritabanını açar.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late BudgetRepository repo;
  final now = DateTime(2026, 12, 10, 12);
  final advisors = Advisor.parseList(File('assets/danisman/danismanlar.json').readAsStringSync());

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = BudgetRepository(db);
  });

  /// Sonsuz animasyonlar yüzünden `pumpAndSettle` yerine sabit süre ilerletilir.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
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

  /// Ağacı söküp bekleyen zamanlayıcıları ve veritabanını kapatır.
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

  Future<void> onboardInRepo({int? income = 4500000}) => repo.completeOnboarding(
    advisorId: 'kiz',
    income: income,
    categories: const [
      NewCategory('Kira', 'rent', .355),
      NewCategory('Gıda', 'food', .2),
      NewCategory('Kozmetik', 'cosmetics', .04),
    ],
    now: now,
  );

  Future<void> quickAdd(WidgetTester tester, String digits, String category) async {
    await tap(tester, find.byKey(const Key('add')));
    for (final digit in digits.split('')) {
      await tap(tester, find.byKey(Key('key-$digit')));
    }
    await tap(tester, find.byKey(Key('pick-$category')));
  }

  testWidgets('tanıtım: yakında olan seçilemez, maaş atlanır, ana sayfa açılır', (tester) async {
    await open(tester);
    expect(find.text('Danışmanını seç, ilki bizden.'), findsOneWidget);
    await tap(tester, find.byKey(const Key('advisor-kedi')));
    expect(tester.widget<FilledButton>(find.byKey(const Key('next'))).onPressed, isNull);
    await tap(tester, find.byKey(const Key('advisor-kiz')));
    expect(find.textContaining('Selam, ben Kuru!'), findsOneWidget);
    await tap(tester, find.byKey(const Key('next')));
    expect(find.text('Yazdıkların sadece bu telefonda. Biz bile göremeyiz.'), findsOneWidget);
    await tap(tester, find.text('Hadi başlayalım'));
    await tap(tester, find.text('Şimdilik geç'));
    await tap(tester, find.text('Hazırım'));

    expect((await repo.loadSettings()).onboardingDone, isTrue);
    expect((await repo.loadMonth(now)).categories.length, 8);
    expect(find.text('Harcanan'), findsOneWidget);
    expect(find.textContaining('aştın'), findsNothing);
    await close(tester);
  });

  testWidgets('tanıtım küçük ekranda ve büyük yazıda taşmaz', (tester) async {
    await open(tester, size: const Size(320, 568), textScale: 1.6);
    await tap(tester, find.byKey(const Key('advisor-kiz')));
    await tap(tester, find.byKey(const Key('next')));
    await tap(tester, find.text('Hadi başlayalım'));
    await tap(tester, find.text('Şimdilik geç'));
    await tap(tester, find.text('Hazırım'));
    await tap(tester, find.byKey(const Key('add')));
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('tek kalem dokunuşu kaydeder, sıfır tutar kaydetmez', (tester) async {
    await onboardInRepo();
    await open(tester);
    await tap(tester, find.byKey(const Key('add')));
    await tap(tester, find.byKey(const Key('pick-Gıda')));
    expect((await repo.loadMonth(now)).spent, 0);
    await tap(tester, find.byKey(const Key('key-5')));
    await tap(tester, find.byKey(const Key('key-0')));
    await tap(tester, find.byKey(const Key('pick-Gıda')));
    expect((await repo.loadMonth(now)).spent, 5000);
    expect(find.byKey(const Key('key-5')), findsNothing);
    expect(find.text('50 TL Gıda kaydedildi'), findsOneWidget);
    await close(tester);
  });

  testWidgets('Geri al kaydı siler', (tester) async {
    await onboardInRepo();
    await open(tester);
    await quickAdd(tester, '50', 'Gıda');
    await tap(tester, find.text('Geri al'));
    expect((await repo.loadMonth(now)).spent, 0);
    await close(tester);
  });

  testWidgets('neden sorusu kayıttan sonra gelir; cevaplanmazsa boş kalır', (tester) async {
    await onboardInRepo();
    await open(tester);
    await quickAdd(tester, '50', 'Gıda');
    expect(find.text('Yazdım! Bu neydi?'), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    expect(find.text('Yazdım! Bu neydi?'), findsNothing);
    expect((await repo.loadMonth(now)).categories[1].expenses.single.reason, isNull);

    await quickAdd(tester, '20', 'Gıda');
    await tap(tester, find.text('Kendimi şımarttım'));
    expect((await repo.loadMonth(now)).categories[1].expenses.first.reason, Reason.treat);
    await close(tester);
  });

  testWidgets('açılışta en çok aşan karta gider ve aynı gün tekrar vurmaz', (tester) async {
    await onboardInRepo();
    final categories = (await repo.loadMonth(now)).categories;
    await repo.addExpense(categories[1].id, 1000000, now); // %111
    await repo.addExpense(categories[2].id, 360000, now); // %200
    await open(tester);
    expect(find.text('Pat pat! Kozmetik limitini 1.800 TL aştın.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
    await open(tester);
    expect(find.textContaining('Pat pat!'), findsNothing);
    await close(tester);
  });

  testWidgets('konuşma balonu yorumladığı kartın adını kapatmaz', (tester) async {
    await onboardInRepo();
    final categories = (await repo.loadMonth(now)).categories;
    await repo.addExpense(categories[2].id, 360000, now);
    await open(tester);
    final bubble = tester.getRect(find.byType(SpeechBubble));
    expect(bubble.overlaps(tester.getRect(find.text('Kozmetik'))), isFalse);
    await close(tester);
  });

  testWidgets('maaş binlik ayraçla yazılır ve doğru kaydedilir', (tester) async {
    await open(tester);
    await tap(tester, find.byKey(const Key('advisor-kiz')));
    await tap(tester, find.byKey(const Key('next')));
    await tap(tester, find.text('Hadi başlayalım'));
    await tester.enterText(find.byKey(const Key('salary')), '45000');
    await tester.pump();
    expect(find.text('45.000'), findsOneWidget);
    await tap(tester, find.text('Devam'));
    await tap(tester, find.text('Hazırım'));
    expect((await repo.loadMonth(now)).income, 4500000);
    await close(tester);
  });

  testWidgets('sürüklenip bırakılan kartı yorumlar', (tester) async {
    await onboardInRepo();
    await open(tester);
    final pet = find.byType(AdvisorPet);
    final target = tester.getCenter(find.text('Kozmetik'));
    await tester.drag(pet, target - tester.getCenter(pet));
    await settle(tester);
    expect(find.text('Kozmetik için henüz harcama yok.'), findsOneWidget);
    await close(tester);
  });
}
