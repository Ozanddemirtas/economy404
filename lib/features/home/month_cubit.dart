import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/budget_repository.dart';

/// Bu ayın durumu. `null`: henüz yüklenmedi.
class MonthCubit extends Cubit<MonthSnapshot?> {
  MonthCubit(this._repository, this._clock) : super(null);

  final BudgetRepository _repository;
  final DateTime Function() _clock;

  Future<void> load() async {
    final month = await _repository.loadMonth(_clock());
    if (!isClosed) emit(month);
  }

  Future<int> add(int categoryId, int amount) async {
    final id = await _repository.addExpense(categoryId, amount, _clock());
    await load();
    return id;
  }

  Future<void> remove(int expenseId) async {
    await _repository.deleteExpense(expenseId);
    await load();
  }

  Future<void> setReason(int expenseId, Reason reason) async {
    await _repository.setReason(expenseId, reason);
    await load();
  }

  Future<void> setLimit(int categoryId, int? amount) async {
    await _repository.setLimit(categoryId, amount, _clock());
    await load();
  }

  Future<bool> claimWarning(int categoryId) => _repository.claimWarning(categoryId, _clock());
}
