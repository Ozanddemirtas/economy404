import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/budget_repository.dart';
import '../advisor/advisor.dart';
import '../advisor/domain/advisor_rules.dart';
import '../advisor/advisor_view.dart';

class AdvisorState {
  const AdvisorState({
    this.targetId,
    this.pose = AdvisorPose.selam,
    this.motion = AdvisorMotion.idle,
    this.line = '',
    this.shakeId,
    this.growId,
    this.askExpenseId,
  });

  /// Yanında durulan kalem.
  final int? targetId;
  final AdvisorPose pose;
  final AdvisorMotion motion;
  final String line;
  final int? shakeId;
  final int? growId;

  /// "Bu neydi?" sorusu açık olan harcama.
  final int? askExpenseId;
}

class AdvisorCubit extends Cubit<AdvisorState> {
  AdvisorCubit(this.advisor, {required this.lang, required this.money})
    : super(const AdvisorState());

  final Advisor advisor;
  final String lang;
  final String Function(int kurus) money;

  static const _calmAfter = Duration(milliseconds: 2600);
  static const _askFor = Duration(seconds: 6);

  Timer? _timer;
  CategoryMonth? _asked;

  /// Sözü söylenen kalemin o anki hali.
  CategoryMonth? _shown;
  int _taps = 0;

  void _later(Duration delay, void Function() run) {
    _timer?.cancel();
    _timer = Timer(delay, run);
  }

  String _say(String key, [CategoryMonth? category, int amount = 0]) =>
      advisor.line(key, lang, category: category?.name ?? '', amount: money(amount));

  /// Yorum yapmadan bir kartın yanında dur.
  void rest(int? categoryId) {
    _timer?.cancel();
    _asked = null;
    _shown = null;
    emit(AdvisorState(targetId: categoryId));
  }

  /// Kalemin durumuna göre poz, hareket ve söz.
  AdvisorState _reaction(CategoryMonth c, {int? askExpenseId}) {
    final (pose, motion, line) = switch (c.verdict) {
      Verdict.over => (AdvisorPose.vurYukari, AdvisorMotion.hit, _say('over', c, c.spent - (c.limit ?? 0))),
      Verdict.better => (AdvisorPose.zipla, AdvisorMotion.hop, _say('better', c, c.lastSpent - c.spent)),
      Verdict.onTrack => (AdvisorPose.selam, AdvisorMotion.idle, _say('onTrack', c, (c.limit ?? 0) - c.spent)),
      Verdict.noLimit => (AdvisorPose.selam, AdvisorMotion.idle, _say('noLimit', c, c.spent)),
      Verdict.empty => (AdvisorPose.selam, AdvisorMotion.idle, _say('empty', c)),
    };
    return AdvisorState(
      targetId: c.id,
      pose: pose,
      motion: motion,
      line: askExpenseId == null ? line : _say('askReason'),
      shakeId: c.verdict == Verdict.over ? c.id : null,
      growId: c.verdict == Verdict.better ? c.id : null,
      askExpenseId: askExpenseId,
    );
  }

  void react(CategoryMonth category) {
    _shown = category;
    emit(_reaction(category));
    _calmLater(category);
  }

  void _calmLater(CategoryMonth c) => _later(_calmAfter, () {
    final over = c.verdict == Verdict.over;
    emit(
      AdvisorState(
        targetId: c.id,
        pose: over ? AdvisorPose.uzgun : (c.verdict == Verdict.better ? AdvisorPose.mutlu : AdvisorPose.selam),
        line: over ? _say('cooldown') : state.line,
      ),
    );
  });

  /// Kayıttan sonra: tepki hemen, soru baloncukta.
  void askReason(int expenseId, CategoryMonth category) {
    _asked = category;
    _shown = category;
    emit(_reaction(category, askExpenseId: expenseId));
    _later(_askFor, closeQuestion);
  }

  /// Soru cevaplandı ya da süresi doldu: asıl sözünü söyler.
  void closeQuestion() {
    final asked = _asked;
    if (asked == null || state.askExpenseId == null) return;
    _asked = null;
    react(asked);
  }

  /// Harcama ya da limit değiştiyse eski rakamlı söz ve soru kalkar.
  void sync(MonthSnapshot month) {
    final shown = _shown;
    if (shown == null) return;
    final now = month.byId(shown.id);
    final asked = state.askExpenseId;
    final changed = now == null || now.spent != shown.spent || now.limit != shown.limit;
    final gone = asked != null && !(now?.expenses.any((e) => e.id == asked) ?? false);
    if (changed || gone) rest(now?.id);
  }

  void tap() {
    if (state.askExpenseId != null) return;
    final lines = advisor.tapLines(lang);
    emit(
      AdvisorState(
        targetId: state.targetId,
        pose: AdvisorPose.mutlu,
        motion: AdvisorMotion.hop,
        line: lines.isEmpty ? '' : lines[_taps++ % lines.length],
      ),
    );
    _later(_calmAfter, () => emit(AdvisorState(targetId: state.targetId)));
  }

  void pickUp() {
    _timer?.cancel();
    _asked = null;
    _shown = null;
    emit(AdvisorState(targetId: state.targetId, motion: AdvisorMotion.hop));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
