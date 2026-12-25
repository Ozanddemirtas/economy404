import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/formats.dart';
import '../../app/theme.dart';
import '../../data/budget_repository.dart';
import '../../l10n/app_localizations.dart';
import '../advisor/advisor.dart';
import '../advisor/domain/advisor_rules.dart';
import '../advisor/speech_bubble.dart';
import '../expense/add_expense_sheet.dart';
import 'advisor_cubit.dart';
import 'advisor_pet.dart';
import 'category_card.dart';
import 'category_sheet.dart';
import 'month_cubit.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.repository, required this.advisor, required this.clock});

  final BudgetRepository repository;
  final Advisor advisor;
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final formats = Formats.of(View.of(context).platformDispatcher.locale);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => MonthCubit(repository, clock)..load()),
        BlocProvider(
          create: (_) => AdvisorCubit(advisor, lang: t.localeName, money: formats.money),
        ),
      ],
      child: _HomeView(money: formats.money, clock: clock),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView({required this.money, required this.clock});

  final String Function(int kurus) money;
  final DateTime Function() clock;

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  final _stackKey = GlobalKey();
  final _cardKeys = <int, GlobalKey>{};
  Offset? _pet;
  double _width = 0;
  bool _dragging = false;
  bool _greeted = false;
  final _bubbleKey = GlobalKey();
  final _scroll = ScrollController();
  double _bubbleHeight = 96;

  late final AppLifecycleListener _lifecycle;
  Timer? _midnight;
  late DateTime _day = _today();

  DateTime _today() {
    final now = widget.clock();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshIfNewDay);
    _scheduleMidnight();
  }

  void _scheduleMidnight() {
    _midnight?.cancel();
    final next = DateTime(_day.year, _day.month, _day.day + 1);
    final wait = next.difference(widget.clock()) + const Duration(seconds: 1);
    _midnight = Timer(wait.isNegative ? const Duration(minutes: 1) : wait, _refreshIfNewDay);
  }

  /// Gün döndüyse ayı yeniden yükler ve danışman yeniden bakar.
  Future<void> _refreshIfNewDay() async {
    final today = _today();
    if (today != _day) {
      _day = today;
      await context.read<MonthCubit>().load();
      if (mounted) setState(() => _greeted = false);
    }
    if (mounted) _scheduleMidnight();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _midnight?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  Rect? _cardRect(int id) {
    final card = _cardKeys[id]?.currentContext?.findRenderObject() as RenderBox?;
    final stack = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (card == null || stack == null || !card.hasSize) return null;
    return card.localToGlobal(Offset.zero, ancestor: stack) & card.size;
  }

  /// Danışmanı kartın sağına oturtur; istenirse balonla birlikte ekrana getirir.
  void _moveTo(int id, {bool scroll = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final rect = mounted ? _cardRect(id) : null;
      if (rect == null) return;
      setState(() {
        _pet = Offset(_width - AdvisorPet.width - 12, math.max(0, rect.bottom - AdvisorPet.height));
      });
      if (scroll) _reveal(id);
    });
  }

  /// Balonun boyu ancak çizildikten sonra bilinir.
  void _reveal(int id) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final card = _cardRect(id);
      final pet = _pet;
      if (card == null || pet == null) return;
      final bubble = _bubbleKey.currentContext?.findRenderObject() as RenderBox?;
      if (bubble != null && bubble.hasSize && bubble.size.height != _bubbleHeight) {
        setState(() => _bubbleHeight = bubble.size.height);
      }
      final height = bubble?.size.height ?? 0;
      final below = _isBelow(pet);
      final top = below ? card.top : math.min(card.top, pet.dy + 2 - height);
      final bottom = below ? pet.dy + AdvisorPet.height + height : card.bottom;
      final view = _scroll.position.viewportDimension;
      // Kart üstten %40'ta dursun; balon her durumda ekranda kalsın.
      var offset = card.top - .4 * math.max(0, view - card.height);
      offset = math.max(offset, bottom + 8 - view);
      offset = math.min(offset, top - 8);
      _scroll.animateTo(
        offset.clamp(0, _scroll.position.maxScrollExtent),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  bool _isBelow(Offset pet) => pet.dy + 2 - _bubbleHeight < 8;

  /// İlk açılış: en çok aşan karta gider; aynı uyarı günde bir kez.
  Future<void> _greet(MonthSnapshot month) async {
    final cubit = context.read<AdvisorCubit>();
    final worst = month.worstOverId;
    if (worst != null && await context.read<MonthCubit>().claimWarning(worst)) {
      if (mounted) cubit.react(month.byId(worst)!);
    } else if (mounted && month.categories.isNotEmpty) {
      cubit.rest(worst ?? month.categories.first.id);
    }
  }

  void _drop() {
    setState(() => _dragging = false);
    final month = context.read<MonthCubit>().state!;
    final center = _pet!.dy + AdvisorPet.height * .75;
    CategoryMonth? nearest;
    var best = double.infinity;
    for (final category in month.categories) {
      final rect = _cardRect(category.id);
      if (rect == null) continue;
      final distance = (rect.center.dy - center).abs();
      if (distance < best) {
        best = distance;
        nearest = category;
      }
    }
    if (nearest == null) return;
    context.read<AdvisorCubit>().react(nearest);
    _moveTo(nearest.id, scroll: false);
  }

  Future<T?> _sheet<T>(Widget child) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Palette.cream,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    builder: (_) => child,
  );

  Future<void> _add() async {
    final month = context.read<MonthCubit>();
    final advisor = context.read<AdvisorCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final t = AppLocalizations.of(context);
    final snapshot = month.state;
    if (snapshot == null) return;
    messenger.hideCurrentSnackBar();
    final result = await _sheet<NewExpense>(
      AddExpenseSheet(categories: snapshot.byUsage, money: widget.money),
    );
    if (result == null) return;
    final id = await month.add(result.categoryId, result.amount);
    final category = month.state!.byId(result.categoryId)!;
    advisor.askReason(id, category);
    // Burada gösterilen uyarı açılışta tekrarlanmasın.
    if (category.verdict == Verdict.over) await month.claimWarning(category.id);
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 4),
        persist: false,
        behavior: SnackBarBehavior.floating,
        backgroundColor: Palette.plum,
        content: Text(t.saved(widget.money(result.amount), category.name)),
        action: SnackBarAction(
          label: t.undo,
          textColor: Palette.sun,
          onPressed: () async {
            await month.remove(id);
            advisor.rest(result.categoryId);
          },
        ),
      ),
    );
  }

  void _openCategory(int id) {
    final month = context.read<MonthCubit>();
    _sheet<void>(
      BlocProvider.value(
        value: month,
        child: CategorySheet(categoryId: id, money: widget.money),
      ),
    );
  }

  Future<void> _answer(int expenseId, Reason reason) async {
    final month = context.read<MonthCubit>();
    final advisor = context.read<AdvisorCubit>();
    advisor.closeQuestion();
    await month.setReason(expenseId, reason);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final month = context.watch<MonthCubit>().state;
    if (month == null) return const Scaffold();
    if (!_greeted) {
      _greeted = true;
      // Dinleyiciler kurulduktan sonra; yoksa ilk yer bilgisi kaçar.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _greet(month);
      });
    }
    return MultiBlocListener(
      listeners: [
        BlocListener<AdvisorCubit, AdvisorState>(
          listenWhen: (a, b) => a.targetId != b.targetId || a.askExpenseId != b.askExpenseId,
          listener: (_, state) {
            if (state.targetId != null && !_dragging) _moveTo(state.targetId!);
          },
        ),
        // Kart boyları değişince (limit, silme) yeniden hizalan.
        BlocListener<MonthCubit, MonthSnapshot?>(
          listener: (context, month) {
            if (month != null) context.read<AdvisorCubit>().sync(month);
            final id = context.read<AdvisorCubit>().state.targetId;
            if (id != null) _moveTo(id, scroll: false);
          },
        ),
      ],
      child: Scaffold(
        body: Column(
          children: [
            // Büyük yazıda başlık listeyi yutmasın.
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: _Header(month: month, money: widget.money),
            ),
            Expanded(child: _list(month)),
          ],
        ),
        bottomNavigationBar: _NavBar(
          onAdd: _add,
          onCompare: () => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t.compareSoon), duration: const Duration(seconds: 2)),
          ),
        ),
      ),
    );
  }

  /// Balon danışmanın üstünde durur, yorumladığı kartı kapatmaz.
  /// En üstte yer yoksa altına geçer.
  Widget _bubble(AdvisorState state, Offset pet) {
    final below = _isBelow(pet);
    final width = math.min(230.0, _width - 32);
    return Positioned(
      top: below ? pet.dy + AdvisorPet.height : pet.dy + 2,
      left: (pet.dx + AdvisorPet.width - width).clamp(16, _width - width - 16),
      width: width,
      child: FractionalTranslation(
        translation: Offset(0, below ? 0 : -1),
        child: SpeechBubble(
          key: _bubbleKey,
          text: state.line,
          child: state.askExpenseId == null
              ? null
              : _ReasonChoices(onPick: (r) => _answer(state.askExpenseId!, r)),
        ),
      ),
    );
  }

  Widget _list(MonthSnapshot month) => LayoutBuilder(
    builder: (context, box) {
      _width = box.maxWidth;
      final state = context.watch<AdvisorCubit>().state;
      final cubit = context.read<AdvisorCubit>();
      final pet = _pet;
      return SingleChildScrollView(
        controller: _scroll,
        child: Stack(
          key: _stackKey,
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 150),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final category in month.categories)
                    Padding(
                      key: _cardKeys.putIfAbsent(category.id, GlobalKey.new),
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CategoryCard(
                        category: category,
                        money: widget.money,
                        shaking: state.shakeId == category.id,
                        growing: state.growId == category.id,
                        onTap: () => _openCategory(category.id),
                      ),
                    ),
                ],
              ),
            ),
            if (pet != null)
              AnimatedPositioned(
                duration: _dragging ? Duration.zero : const Duration(milliseconds: 550),
                curve: Curves.easeOutBack,
                left: pet.dx,
                top: pet.dy,
                child: AdvisorPet(
                  advisor: cubit.advisor,
                  pose: state.pose,
                  motion: state.motion,
                  onTap: cubit.tap,
                  onDragStart: () {
                    setState(() => _dragging = true);
                    cubit.pickUp();
                  },
                  onDragUpdate: (delta) => setState(() {
                    final next = _pet! + delta;
                    _pet = Offset(
                      next.dx.clamp(0, _width - AdvisorPet.width),
                      math.max(0, next.dy),
                    );
                  }),
                  onDragEnd: _drop,
                ),
              ),
            if (pet != null && !_dragging && state.line.isNotEmpty)
              _bubble(state, pet),
          ],
        ),
      );
    },
  );
}

class _ReasonChoices extends StatelessWidget {
  const _ReasonChoices({required this.onPick});
  final ValueChanged<Reason> onPick;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        spacing: 6,
        children: [
          for (final reason in Reason.values)
            ActionChip(
              label: Text(reasonLabel(t, reason)),
              labelStyle: body(13, 800),
              backgroundColor: Palette.cream,
              side: BorderSide.none,
              onPressed: () => onPick(reason),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.month, required this.money});

  final MonthSnapshot month;
  final String Function(int kurus) money;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final income = month.income;
    final left = (income ?? 0) - month.spent;
    final shown = DateTime.parse('${month.monthId}-01');
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 16, 20, 18),
      decoration: const BoxDecoration(
        color: Palette.sun,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(MaterialLocalizations.of(context).formatMonthYear(shown), style: body(15, 800)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(money(income == null ? month.spent : left), style: display(42)),
          ),
          if (income == null)
            Text(t.spent, style: body(14))
          else ...[
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: math.min(1, month.spent / math.max(1, income)),
              minHeight: 10,
              borderRadius: BorderRadius.circular(9),
              backgroundColor: const Color(0x90FFFFFF),
              color: Palette.plum,
            ),
            const SizedBox(height: 6),
            Text(
              '${left < 0 ? t.overIncome : t.left}. ${t.spentAmount(money(month.spent))}',
              style: body(14),
            ),
          ],
        ],
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.onAdd, required this.onCompare});

  final VoidCallback onAdd;
  final VoidCallback onCompare;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Material(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(foregroundColor: Palette.plum),
                  child: Text(t.thisMonth),
                ),
              ),
              Semantics(
                button: true,
                label: t.addExpense,
                child: Material(
                  color: Palette.coral,
                  borderRadius: BorderRadius.circular(24),
                  child: InkWell(
                    key: const Key('add'),
                    onTap: onAdd,
                    borderRadius: BorderRadius.circular(24),
                    child: const SizedBox.square(
                      dimension: 64,
                      child: Icon(Icons.add_rounded, size: 40, color: Palette.plum),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: TextButton(onPressed: onCompare, child: Text(t.compare)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
