import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../app/grouped_digits.dart';
import '../../app/theme.dart';
import '../../data/budget_repository.dart';
import '../../l10n/app_localizations.dart';
import 'month_cubit.dart';

String reasonLabel(AppLocalizations t, Reason reason) => switch (reason) {
  Reason.need => t.reasonNeed,
  Reason.work => t.reasonWork,
  Reason.treat => t.reasonTreat,
};

/// Kalem ayrıntısı: limit, bu ayki harcamalar, silme.
class CategorySheet extends StatefulWidget {
  const CategorySheet({super.key, required this.categoryId, required this.money});

  final int categoryId;
  final String Function(int kurus) money;

  @override
  State<CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<CategorySheet> {
  TextEditingController? _field;
  bool _saving = false;

  /// Silince liste kayar; ikinci dokunuş sıradaki harcamayı silmesin.
  Timer? _deleteLock;
  TextEditingController get _controller => _field!;

  String _initialLimit() {
    final limit = context.read<MonthCubit>().state?.byId(widget.categoryId)?.limit;
    if (limit == null) return '';
    final locale = AppLocalizations.of(context).localeName;
    return NumberFormat.decimalPattern(locale).format(limit ~/ 100);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _field ??= TextEditingController(text: _initialLimit());
  }

  @override
  void dispose() {
    _deleteLock?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    _saving = true;
    final value = _controller.text.isEmpty ? null : digitsOf(_controller.text);
    final route = ModalRoute.of(context)!;
    final navigator = Navigator.of(context);
    await context.read<MonthCubit>().setLimit(
      widget.categoryId,
      value == null ? null : value * 100,
    );
    // Bu arada kapatıldıysa alttaki sayfayı kapatma.
    if (mounted && route.isCurrent) navigator.pop();
  }

  void _delete(int expenseId) {
    if (_deleteLock?.isActive ?? false) return;
    _deleteLock = Timer(const Duration(milliseconds: 600), () {});
    context.read<MonthCubit>().remove(expenseId);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final cubit = context.watch<MonthCubit>();
    final category = cubit.state?.byId(widget.categoryId);
    if (category == null) return const SizedBox();
    return Padding(
      padding: EdgeInsets.only(
        bottom: math.max(
          MediaQuery.viewInsetsOf(context).bottom,
          MediaQuery.viewPaddingOf(context).bottom,
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(category.name, style: display(25)),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              inputFormatters: [GroupedDigits(t.localeName)],
              style: display(28),
              decoration: InputDecoration(labelText: t.monthlyLimit),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: _save,
              child: Text(t.saveLimit),
            ),
            const SizedBox(height: 16),
            Text(t.thisMonthExpenses, style: body(17, 800)),
            if (category.expenses.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(t.none, style: body(15, 500, Palette.mute)),
              ),
            for (final expense in category.expenses)
              Container(
                key: ValueKey(expense.id),
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.only(left: 14, right: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        [
                          widget.money(expense.amount),
                          if (expense.reason != null) reasonLabel(t, expense.reason!),
                        ].join(', '),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _delete(expense.id),
                      style: TextButton.styleFrom(foregroundColor: Palette.alert),
                      child: Text(t.delete),
                    ),
                  ],
                ),
              ),
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(t.close)),
          ],
        ),
      ),
    );
  }
}
