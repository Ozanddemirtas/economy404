import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/budget_repository.dart';
import '../advisor/advisor.dart';

/// Hazır kalemler ve limitlerinin gelire oranı.
const defaultCategories = [
  ('rent', .355), ('bills', .07), ('food', .2), ('cosmetics', .04), //
  ('clothing', .05), ('tech', .05), ('transport', .065), ('fun', .06),
];

class DraftCategory {
  const DraftCategory({required this.icon, required this.share, this.name, this.on = true});
  final String icon;
  final double share;

  /// Boşsa hazır kalemdir, adı dile göre verilir.
  final String? name;
  final bool on;

  DraftCategory toggled() => DraftCategory(icon: icon, share: share, name: name, on: !on);
}

class OnboardingState {
  const OnboardingState({
    this.step = 0,
    this.advisor,
    this.income,
    required this.categories,
    this.done = false,
  });
  final int step;
  final Advisor? advisor;
  final int? income;
  final List<DraftCategory> categories;
  final bool done;

  bool get canFinish => categories.any((c) => c.on);

  OnboardingState copyWith({
    int? step,
    Advisor? advisor,
    int? Function()? income,
    List<DraftCategory>? categories,
    bool? done,
  }) => OnboardingState(
    step: step ?? this.step,
    advisor: advisor ?? this.advisor,
    income: income == null ? this.income : income(),
    categories: categories ?? this.categories,
    done: done ?? this.done,
  );
}

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._repository, this._clock)
    : super(
        OnboardingState(
          categories: [
            for (final (icon, share) in defaultCategories) DraftCategory(icon: icon, share: share),
          ],
        ),
      );

  final BudgetRepository _repository;
  final DateTime Function() _clock;

  void select(Advisor advisor) {
    if (advisor.ready) emit(state.copyWith(advisor: advisor));
  }

  void next() {
    if (state.advisor != null && state.step < 3) emit(state.copyWith(step: state.step + 1));
  }

  void back() {
    if (state.step > 0) emit(state.copyWith(step: state.step - 1));
  }

  void setIncome(int? kurus) {
    emit(state.copyWith(income: () => kurus));
    next();
  }

  void toggle(int index) => emit(
    state.copyWith(
      categories: [
        for (final (i, c) in state.categories.indexed) i == index ? c.toggled() : c,
      ],
    ),
  );

  void addCategory(String name, String Function(String icon) defaultName) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final same = state.categories.indexWhere(
      (c) => (c.name ?? defaultName(c.icon)).toLowerCase() == trimmed.toLowerCase(),
    );
    if (same >= 0) {
      // Zaten var: kapalıysa aç.
      if (!state.categories[same].on) toggle(same);
      return;
    }
    emit(
      state.copyWith(
        categories: [
          ...state.categories,
          DraftCategory(icon: 'other', share: .03, name: trimmed),
        ],
      ),
    );
  }

  Future<void> finish(String Function(String icon) defaultName) async {
    final advisor = state.advisor;
    if (advisor == null || !state.canFinish || state.done) return;
    await _repository.completeOnboarding(
      advisorId: advisor.id,
      income: state.income,
      categories: [
        for (final c in state.categories)
          if (c.on) NewCategory(c.name ?? defaultName(c.icon), c.icon, c.share),
      ],
      now: _clock(),
    );
    emit(state.copyWith(done: true));
  }
}
