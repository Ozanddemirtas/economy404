import 'dart:io';

import 'package:budgettrack/features/advisor/advisor.dart';
import 'package:budgettrack/features/advisor/advisor_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final advisors = Advisor.parseList(File('assets/danisman/danismanlar.json').readAsStringSync());

  test('beş danışman var, yalnız kız hazır', () {
    expect(advisors.map((a) => a.id), ['kiz', 'erkek', 'kedi', 'kopek', 'sincap']);
    expect(advisors.where((a) => a.ready).map((a) => a.id), ['kiz']);
  });

  test('hazır her danışmanın yedi pozu ve iki dilde bütün sözleri var', () {
    const keys = ['greeting', 'privacy', 'over', 'cooldown', 'better', 'onTrack', 'noLimit', 'empty', 'askReason'];
    for (final advisor in advisors.where((a) => a.ready)) {
      for (final pose in AdvisorPose.values) {
        expect(File(advisor.poseAsset(pose)).existsSync(), isTrue, reason: advisor.poseAsset(pose));
      }
      for (final lang in ['tr', 'en']) {
        for (final key in keys) {
          expect(advisor.line(key, lang), isNotEmpty, reason: '$lang.$key');
        }
        expect(advisor.tapLines(lang), isNotEmpty);
      }
    }
  });

  test('söz yer tutucuları doldurulur, bilinmeyen dil İngilizceye düşer', () {
    final kuru = advisors.first;
    expect(kuru.line('over', 'tr', category: 'Gıda', amount: '50 TL'), 'Pat pat! Gıda limitini 50 TL aştın.');
    expect(kuru.line('privacy', 'de'), 'Our secret, promise!');
  });

  Widget host(Widget child, {bool reduce = false}) => MaterialApp(
    home: MediaQuery(data: MediaQueryData(disableAnimations: reduce), child: child),
  );

  String shown(WidgetTester tester) =>
      (tester.widget<Image>(find.byType(Image)).image as AssetImage).assetName;

  testWidgets('vurma iki poz arasında 170 ms ile geçer', (tester) async {
    await tester.pumpWidget(
      host(AdvisorView(advisor: advisors.first, pose: AdvisorPose.vurYukari, motion: AdvisorMotion.hit)),
    );
    expect(shown(tester), endsWith('vur_yukari.png'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(shown(tester), endsWith('vur_asagi.png'));
  });

  testWidgets('hareket azaltılmışsa poz sabit kalır', (tester) async {
    await tester.pumpWidget(
      host(
        AdvisorView(advisor: advisors.first, pose: AdvisorPose.vurYukari, motion: AdvisorMotion.hit),
        reduce: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(shown(tester), endsWith('vur_yukari.png'));
  });
}
