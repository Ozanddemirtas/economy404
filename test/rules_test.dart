import 'package:budgettrack/core/money.dart';
import 'package:budgettrack/features/advisor/domain/advisor_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tuş takımı metni kuruşa çevrilir', () {
    expect(parseKeypad('12,5'), 1250);
    expect(parseKeypad('12,05'), 1205);
    expect(parseKeypad('250'), 25000);
    expect(parseKeypad(''), 0);
    expect(parseKeypad('0,'), 0);
  });

  test('tuş takımı iki kuruş hanesinden ve dokuz tam haneden fazlasını almaz', () {
    expect(pressKey('', ','), '0,');
    expect(pressKey('0', '5'), '5');
    expect(pressKey('1,25', '9'), '1,25');
    expect(pressKey('1,2', ','), '1,2');
    expect(pressKey('123456789', '1'), '123456789');
    expect(pressKey('12', '<'), '1');
    expect(pressKey('', '<'), '');
  });

  test('para yerel biçimde, kuruş yoksa küsuratsız yazılır', () {
    expect(formatMoney(125000, 'tr', 'TRY'), '1.250 TL');
    expect(formatMoney(1205, 'tr', 'TRY'), '12,05 TL');
    expect(formatMoney(-50000, 'tr', 'TRY'), '-500 TL');
    expect(formatMoney(125000, 'en_US', 'USD'), r'$1,250');
  });

  test('karar', () {
    expect(judge(spent: 101, limit: 100, lastSpent: 500), Verdict.over);
    expect(judge(spent: 90, limit: 100, lastSpent: 95), Verdict.better);
    expect(judge(spent: 90, limit: 100, lastSpent: 0), Verdict.onTrack);
    expect(judge(spent: 0, limit: 100, lastSpent: 95), Verdict.empty);
    expect(judge(spent: 90, limit: null, lastSpent: 0), Verdict.noLimit);
    expect(judge(spent: 90, limit: null, lastSpent: 95), Verdict.better);
  });

  test('başlangıç limiti gelirin payıdır, 100 birime yuvarlanır', () {
    expect(defaultLimit(4500000, .355), 1600000);
    expect(defaultLimit(null, .2), isNull);
    expect(defaultLimit(4500000, 0), isNull);
  });

  test('en çok aşan kalem oranla seçilir, sıfır limit en üsttedir', () {
    expect(worstOver([(id: 1, spent: 150, limit: 100), (id: 2, spent: 1900, limit: 1000), (id: 3, spent: 5, limit: null)]), 2);
    expect(worstOver([(id: 1, spent: 900, limit: 100), (id: 2, spent: 1, limit: 0)]), 2);
    expect(worstOver([(id: 1, spent: 90, limit: 100)]), isNull);
  });
}
