import 'package:flutter/material.dart';

import '../data/budget_repository.dart';
import '../features/advisor/advisor.dart';
import '../features/home/home_page.dart';
import '../features/onboarding/onboarding_page.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';

class KuruApp extends StatelessWidget {
  const KuruApp({super.key, required this.repository, required this.advisors, required this.clock});

  final BudgetRepository repository;
  final List<Advisor> advisors;
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Kuru',
    debugShowCheckedModeBanner: false,
    theme: appTheme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    // Desteklenmeyen dilde İngilizce.
    localeResolutionCallback: (locale, supported) =>
        supported.firstWhere((s) => s.languageCode == locale?.languageCode, orElse: () => const Locale('en')),
    home: _Root(repository: repository, advisors: advisors, clock: clock),
  );
}

class _Root extends StatefulWidget {
  const _Root({required this.repository, required this.advisors, required this.clock});

  final BudgetRepository repository;
  final List<Advisor> advisors;
  final DateTime Function() clock;

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  late Future<AppSettings> _settings = widget.repository.loadSettings();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _settings,
    builder: (context, snapshot) {
      final settings = snapshot.data;
      if (settings == null) return const ColoredBox(color: Palette.sun);
      if (!settings.onboardingDone) {
        return OnboardingPage(
          repository: widget.repository,
          advisors: widget.advisors,
          clock: widget.clock,
          onDone: () => setState(() {
            _settings = widget.repository.loadSettings();
          }),
        );
      }
      return HomePage(
        repository: widget.repository,
        advisor: widget.advisors.firstWhere(
          (a) => a.ready && a.id == settings.advisorId,
          orElse: () => widget.advisors.firstWhere((a) => a.ready),
        ),
        clock: widget.clock,
      );
    },
  );
}
