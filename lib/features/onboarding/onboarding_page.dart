import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../app/grouped_digits.dart';
import '../../app/theme.dart';
import '../../data/budget_repository.dart';
import '../../l10n/app_localizations.dart';
import '../advisor/advisor.dart';
import '../advisor/advisor_view.dart';
import '../advisor/speech_bubble.dart';
import 'onboarding_cubit.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.repository,
    required this.advisors,
    required this.clock,
    required this.onDone,
  });

  final BudgetRepository repository;
  final List<Advisor> advisors;
  final DateTime Function() clock;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OnboardingCubit(repository, clock),
    child: BlocConsumer<OnboardingCubit, OnboardingState>(
      listenWhen: (a, b) => a.done != b.done,
      listener: (_, _) => onDone(),
      builder: (context, state) => PopScope(
        canPop: state.step == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.read<OnboardingCubit>().back();
        },
        child: Scaffold(
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: _Arriving(
              key: ValueKey(state.step),
              child: switch (state.step) {
                0 => _ChooseStep(state: state, advisors: advisors),
                1 => _PrivacyStep(state: state),
                2 => _SalaryStep(state: state),
                _ => _CategoriesStep(state: state),
              },
            ),
          ),
        ),
      ),
    ),
  );
}

/// Yeni adım gelirken kısa süre dokunuş almaz: çift dokunma adım atlamasın.
class _Arriving extends StatefulWidget {
  const _Arriving({super.key, required this.child});
  final Widget child;

  @override
  State<_Arriving> createState() => _ArrivingState();
}

class _ArrivingState extends State<_Arriving> {
  late final Timer _timer = Timer(const Duration(milliseconds: 450), () {
    setState(() => _ready = true);
  });
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AbsorbPointer(absorbing: !_ready, child: widget.child);
}

/// Üstte sahne, altta beyaz kart. Sahne küçülür, kart gerekirse kayar.
class _Frame extends StatelessWidget {
  const _Frame({required this.color, required this.stage, required this.step, required this.card});

  final Color color;
  final Widget stage;
  final int step;
  final List<Widget> card;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: color,
    child: SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, box) => Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      child: FittedBox(alignment: Alignment.bottomCenter, child: stage),
                    ),
                  ),
                  if (step > 0)
                    Positioned(
                      left: 4,
                      top: 4,
                      child: IconButton(
                        key: const Key('back'),
                        onPressed: context.read<OnboardingCubit>().back,
                        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                        icon: const Icon(Icons.arrow_back_rounded, color: Palette.plum),
                      ),
                    ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight * .72),
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    22,
                    24,
                    18 + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [...card.take(card.length - 1), _Dots(step), card.last],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Dots extends StatelessWidget {
  const _Dots(this.step);
  final int step;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 4; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 3.5),
            width: i == step ? 28 : 9,
            height: 9,
            decoration: BoxDecoration(
              color: i == step ? Palette.coral : const Color(0xFFE6DCEA),
              borderRadius: BorderRadius.circular(9),
            ),
          ),
      ],
    ),
  );
}

/// Güneş dairesi, konuşma balonu ve büyük danışman.
class _Stage extends StatelessWidget {
  const _Stage({
    required this.advisor,
    required this.pose,
    this.motion = AdvisorMotion.idle,
    this.line,
    this.size = 220,
  });

  final Advisor advisor;
  final AdvisorPose pose;
  final AdvisorMotion motion;
  final String? line;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 320,
    height: size / AdvisorView.aspect + (line == null ? 24 : 108),
    child: Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Positioned(
          bottom: -90,
          child: Container(
            width: size * 1.55,
            height: size * 1.55,
            decoration: const BoxDecoration(color: Color(0x70FFFFFF), shape: BoxShape.circle),
          ),
        ),
        AdvisorView(advisor: advisor, pose: pose, motion: motion, width: size),
        if (line != null)
          Positioned(
            top: 0,
            left: 16,
            right: 16,
            child: SpeechBubble(text: line!),
          ),
      ],
    ),
  );
}

Text _title(String text) => Text(text, textAlign: TextAlign.center, style: display(28));

Padding _subtitle(String text) => Padding(
  padding: const EdgeInsets.only(top: 8),
  child: Text(text, textAlign: TextAlign.center, style: body(16, 500, Palette.mute)),
);

class _ChooseStep extends StatelessWidget {
  const _ChooseStep({required this.state, required this.advisors});

  final OnboardingState state;
  final List<Advisor> advisors;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final lang = t.localeName;
    final selected = state.advisor;
    return _Frame(
      color: Palette.sun,
      step: 0,
      stage: _Stage(
        advisor: selected ?? advisors.firstWhere((a) => a.ready),
        pose: AdvisorPose.selam,
        motion: selected == null ? AdvisorMotion.idle : AdvisorMotion.hop,
        line: selected?.line('greeting', lang),
      ),
      card: [
        _title(t.chooseAdvisor),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final advisor in advisors)
              Expanded(
                child: _AdvisorTile(advisor: advisor, selected: advisor.id == selected?.id),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          t.buyOthersLater,
          textAlign: TextAlign.center,
          style: body(13, 700, Palette.mute),
        ),
        FilledButton(
          key: const Key('next'),
          onPressed: selected == null ? null : context.read<OnboardingCubit>().next,
          child: Text(t.next),
        ),
      ],
    );
  }
}

class _AdvisorTile extends StatelessWidget {
  const _AdvisorTile({required this.advisor, required this.selected});

  final Advisor advisor;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Semantics(
      button: true,
      enabled: advisor.ready,
      selected: selected,
      child: GestureDetector(
        key: Key('advisor-${advisor.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => context.read<OnboardingCubit>().select(advisor),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 66,
              width: double.infinity,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: advisor.ready ? Palette.cream : const Color(0xFFF1ECF3),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? Palette.coral : Colors.transparent,
                  width: 3,
                ),
              ),
              child: advisor.ready
                  ? Image.asset(advisor.poseAsset(AdvisorPose.mutlu))
                  : const Icon(Icons.lock_rounded, color: Color(0xFFB7A8BD)),
            ),
            const SizedBox(height: 4),
            Text(advisor.name(t.localeName), style: body(13, 800), maxLines: 1),
            if (!advisor.ready)
              FittedBox(child: Text(t.comingSoon, style: body(11, 700, Palette.mute))),
          ],
        ),
      ),
    );
  }
}

class _PrivacyStep extends StatelessWidget {
  const _PrivacyStep({required this.state});
  final OnboardingState state;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return _Frame(
      color: Palette.paleMint,
      step: 1,
      stage: _Stage(
        advisor: state.advisor!,
        pose: AdvisorPose.mutlu,
        line: state.advisor!.line('privacy', t.localeName),
        size: 240,
      ),
      card: [
        const Icon(Icons.lock_rounded, color: Palette.mint, size: 32),
        const SizedBox(height: 6),
        _title(t.privacyTitle),
        _subtitle(t.privacyBody),
        FilledButton(
          onPressed: context.read<OnboardingCubit>().next,
          child: Text(t.letsStart),
        ),
      ],
    );
  }
}

class _SalaryStep extends StatefulWidget {
  const _SalaryStep({required this.state});
  final OnboardingState state;

  @override
  State<_SalaryStep> createState() => _SalaryStepState();
}

class _SalaryStepState extends State<_SalaryStep> {
  late final _controller = TextEditingController(
    text: widget.state.income == null
        ? ''
        : NumberFormat.decimalPattern(AppLocalizations.of(context).localeName).format(widget.state.income! ~/ 100),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final cubit = context.read<OnboardingCubit>();
    return _Frame(
      color: Palette.pink,
      step: 2,
      stage: _Stage(advisor: widget.state.advisor!, pose: AdvisorPose.selam, size: 160),
      card: [
        _title(t.salaryTitle),
        _subtitle(t.salaryBody),
        const SizedBox(height: 16),
        TextField(
          key: const Key('salary'),
          controller: _controller,
          keyboardType: TextInputType.number,
          inputFormatters: [GroupedDigits(t.localeName)],
          style: display(30),
          decoration: InputDecoration(labelText: t.salaryLabel, fillColor: Palette.cream),
        ),
        ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, value, _) {
            final amount = digitsOf(value.text);
            return FilledButton(
              onPressed: amount == 0 ? null : () => cubit.setIncome(amount * 100),
              child: Text(t.next),
            );
          },
        ),
        TextButton(onPressed: () => cubit.setIncome(null), child: Text(t.skip)),
      ].fixLast(),
    );
  }
}

extension on List<Widget> {
  /// Son iki düğmeyi tek blok yapar; noktalar ikisinin üstünde kalır.
  List<Widget> fixLast() => [
    ...take(length - 2),
    Column(mainAxisSize: MainAxisSize.min, children: skip(length - 2).toList()),
  ];
}

String categoryName(AppLocalizations t, String icon) => switch (icon) {
  'rent' => t.catRent,
  'bills' => t.catBills,
  'food' => t.catFood,
  'cosmetics' => t.catCosmetics,
  'clothing' => t.catClothing,
  'tech' => t.catTech,
  'transport' => t.catTransport,
  'fun' => t.catFun,
  _ => icon,
};

class _CategoriesStep extends StatefulWidget {
  const _CategoriesStep({required this.state});
  final OnboardingState state;

  @override
  State<_CategoriesStep> createState() => _CategoriesStepState();
}

class _CategoriesStepState extends State<_CategoriesStep> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final t = AppLocalizations.of(context);
    context.read<OnboardingCubit>().addCategory(
      _controller.text,
      (icon) => categoryName(t, icon),
    );
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final cubit = context.read<OnboardingCubit>();
    return _Frame(
      color: Palette.cream,
      step: 3,
      stage: _Stage(advisor: widget.state.advisor!, pose: AdvisorPose.mutlu, size: 110),
      card: [
        _title(t.categoriesTitle),
        _subtitle(t.categoriesBody),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (i, c) in widget.state.categories.indexed)
              FilterChip(
                label: Text(c.name ?? categoryName(t, c.icon)),
                selected: c.on,
                showCheckmark: false,
                labelStyle: body(15, 800, c.on ? Colors.white : Palette.plum),
                backgroundColor: Palette.cream,
                selectedColor: Palette.plum,
                side: BorderSide.none,
                onSelected: (_) => cubit.toggle(i),
              ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _controller,
          inputFormatters: [LengthLimitingTextInputFormatter(18)],
          onSubmitted: (_) => _add(),
          decoration: InputDecoration(
            hintText: t.newCategoryHint,
            fillColor: Palette.cream,
            suffixIcon: TextButton(onPressed: _add, child: Text(t.add)),
          ),
        ),
        FilledButton(
          onPressed: widget.state.canFinish
              ? () {
                  // Yazılıp "Ekle" denmemiş kalem kaybolmasın.
                  _add();
                  cubit.finish((icon) => categoryName(t, icon));
                }
              : null,
          child: Text(t.ready),
        ),
      ],
    );
  }
}
