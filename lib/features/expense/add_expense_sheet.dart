import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../../core/money.dart';
import '../../data/budget_repository.dart';
import '../../l10n/app_localizations.dart';

typedef NewExpense = ({int categoryId, int amount});

/// Tutarı yaz, kaleme dokun: biter. "Kaydet" düğmesi yoktur.
class AddExpenseSheet extends StatefulWidget {
  const AddExpenseSheet({super.key, required this.categories, required this.money});

  /// En çok kullanılana göre sıralı.
  final List<CategoryMonth> categories;
  final String Function(int kurus) money;

  @override
  State<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<AddExpenseSheet> {
  String _input = '';

  void _press(String key) {
    HapticFeedback.selectionClick();
    setState(() => _input = pressKey(_input, key));
  }

  void _pick(CategoryMonth category) {
    final amount = parseKeypad(_input);
    if (amount == 0) return;
    Navigator.of(context).pop<NewExpense>((categoryId: category.id, amount: amount));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final keyHeight = (MediaQuery.sizeOf(context).height * .065).clamp(44.0, 58.0);
    final ready = parseKeypad(_input) > 0;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.viewPaddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _input.isEmpty ? '0' : _input,
            key: const Key('amount'),
            textAlign: TextAlign.center,
            style: display(44, ready ? Palette.plum : Palette.mute),
          ),
          Text(
            t.typeThenTap,
            textAlign: TextAlign.center,
            style: body(14, 700, Palette.mute),
          ),
          const SizedBox(height: 10),
          for (final row in const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
            [',', '0', '<'],
          ])
            Row(
              children: [
                for (final key in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          key: Key('key-$key'),
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _press(key),
                          child: SizedBox(
                            height: keyHeight,
                            child: Center(
                              child: key == '<'
                                  ? Icon(Icons.backspace_outlined, semanticLabel: t.erase)
                                  : FittedBox(child: Text(key, style: display(26))),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in widget.categories)
                FilledButton(
                  key: Key('pick-${category.name}'),
                  onPressed: () => _pick(category),
                  style: FilledButton.styleFrom(
                    backgroundColor: ready ? Palette.plum : Colors.white,
                    foregroundColor: ready ? Colors.white : Palette.mute,
                    minimumSize: const Size(44, 48),
                  ),
                  child: Text(category.name),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
