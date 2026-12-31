import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/core/constants/assets_path_constants.dart';
import 'package:anime_flow/core/utils/system_util.dart';
import 'package:anime_flow/features/auth/auth_api.dart';
import 'package:anime_flow/features/source/source.dart';
import 'package:anime_flow/features/source/source_ui.dart';
import 'package:anime_flow/shared/widgets/login_form.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key, required this.onFinish});

  final Future<void> Function() onFinish;

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  int _step = 0;
  bool _checkingRules = false;
  bool _saving = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(isLoggedInProvider, (_, session) {
      if (session.value == true) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _enter();
        });
        WidgetsBinding.instance.ensureVisualUpdate();
      }
    }, fireImmediately: true);
  }

  Future<void> _enter() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.onFinish();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
      );
    }
  }

  bool get _locked => _saving || _submitting || _checkingRules;

  Future<void> _next() async {
    if (_locked) return;
    if (_step == 0) {
      _moveTo(1);
      return;
    }

    setState(() => _checkingRules = true);
    try {
      final installed = await ref.read(sourceServiceProvider).hasInstalledRules();
      if (!mounted || _step != 1) return;
      if (!installed) {
        final l10n = AppLocalizations.of(context);
        final skip = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.introNoRules),
            content: Text(l10n.introNoRulesBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(l10n.introRulesLater),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.introChooseRules),
              ),
            ],
          ),
        );
        if (skip != true) return;
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).loadFailed)),
      );
      return;
    } finally {
      if (mounted) setState(() => _checkingRules = false);
    }
    if (mounted) _moveTo(2);
  }

  void _moveTo(int step) {
    if (_locked || step < 0 || step > 2) return;
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (title, body) = switch (_step) {
      0 => (l10n.introWelcome, l10n.introAbout),
      1 => (l10n.introRules, l10n.introRulesBody),
      _ => (l10n.introAccount, l10n.introAccountBody),
    };

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _moveTo(_step - 1);
      },
      child: Scaffold(
        backgroundColor: colors.surface,
        body: LayoutBuilder(builder: (context, box) {
          final wide = box.maxWidth >= 840;
          final short = box.maxHeight < 490;
          final inset = wide ? 48.0 : 24.0;
          final header = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(title,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: _step == 0 ? (wide ? 44 : 34) : 27,
                    letterSpacing: -.8,
                    height: 1.18,
                    fontWeight: FontWeight.w900,
                  )),
              if (wide && _step == 0)
                const _WelcomeFeatures()
              else ...[
                const SizedBox(height: 10),
                Text(body,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: _step == 0 ? 17 : 15,
                      height: 1.55,
                      color: colors.onSurfaceVariant,
                    )),
              ],
            ],
          );
          final panel = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                  child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                switchInCurve: Curves.easeOutCubic,
                layoutBuilder: (currentChild, _) => currentChild!,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position:
                        Tween(begin: const Offset(.02, 0), end: Offset.zero).animate(animation),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: _step == 1
                      ? LayoutBuilder(
                          builder: (context, constraints) => Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (!short)
                                ConstrainedBox(
                                  constraints: BoxConstraints(maxHeight: constraints.maxHeight / 3),
                                  child: SingleChildScrollView(
                                    padding: const EdgeInsets.only(top: 16, bottom: 8),
                                    child: header,
                                  ),
                                ),
                              const Expanded(child: RulePicker()),
                              const SizedBox(height: 20),
                            ],
                          ),
                        )
                      : Align(
                          alignment: wide && _step == 0 ? Alignment.center : Alignment.topCenter,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                header,
                                if (_step == 2) ...[
                                  const SizedBox(height: 24),
                                  LoginForm(
                                    onLogin: ref.read(accountControllerProvider).login,
                                    onAuthorize: () =>
                                        ref.read(userOAuthControllerProvider.notifier).openOAuthPage(),
                                    onSubmitting: (value) {
                                      if (mounted) setState(() => _submitting = value);
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                ),
              )),
              Row(children: [
                Expanded(
                  flex: 2,
                  child: OutlinedButton.icon(
                    onPressed: _locked
                        ? null
                        : _step == 0
                            ? SystemUtil.closeApplication
                            : () => _moveTo(_step - 1),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: Icon(
                        _step == 0 ? Icons.power_settings_new_rounded : Icons.arrow_back_rounded),
                    label: Text(_step == 0 ? l10n.introExit : l10n.back),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: _step == 2
                      ? TextButton.icon(
                          onPressed: _locked ? null : _enter,
                          icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                          iconAlignment: IconAlignment.end,
                          label: Text(l10n.introGuest),
                        )
                      : FilledButton.icon(
                          onPressed: _locked ? null : _next,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: Text(_step == 0 ? l10n.introStart : l10n.introNext,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        ),
                ),
              ]),
              const SizedBox(height: 16),
            ],
          );
          final content = SafeArea(
            top: wide || short,
            left: !wide,
            child: Center(
                child: Container(
              constraints: const BoxConstraints(maxWidth: 610, maxHeight: 850),
              padding: EdgeInsets.symmetric(horizontal: inset),
              child: panel,
            )),
          );
          final poster = _CoastalPoster(step: _step, wide: wide);
          if (wide) {
            return Row(children: [
              Expanded(flex: 11, child: poster),
              Expanded(flex: 10, child: content),
            ]);
          }
          return Column(children: [
            if (!short || _step == 0)
              AnimatedContainer(
                curve: Curves.easeInOutCubic,
                duration: const Duration(milliseconds: 380),
                height: box.maxHeight * (_step == 0 ? .52 : .22),
                child: poster,
              ),
            Expanded(child: content),
          ]);
        }),
      ),
    );
  }
}

class _WelcomeFeatures extends StatelessWidget {
  const _WelcomeFeatures();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final features = [
      (Icons.date_range_outlined, colors.primary, l10n.animeScheduleTitle, l10n.introScheduleHint),
      (Icons.bookmark_border, colors.secondary, l10n.introWatchlist, l10n.introWatchlistHint),
      (Icons.history, colors.tertiary, l10n.introResume, l10n.introResumeHint),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Column(
        children: [
          for (final (icon, color, title, description) in features) ...[
            Divider(height: 1, color: colors.outlineVariant),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(crossAxisAlignment: CrossAxisAlignment.center, spacing: 8, children: [
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Icon(icon, color: color, size: 35),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(description,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: colors.onSurfaceVariant, height: 1.5)),
                    ],
                  ),
                ),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}

class _CoastalPoster extends StatelessWidget {
  const _CoastalPoster({required this.step, required this.wide});

  final int step;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final compact = !wide && step > 0;
    final l10n = AppLocalizations.of(context);
    final stations = [l10n.introStationWelcome, l10n.introStationSources, l10n.introStationAccount];
    return ClipRect(
        child: Stack(fit: StackFit.expand, children: [
      TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        tween: Tween(end: step.toDouble()),
        builder: (context, value, child) => Transform.scale(
          scale: 1 + value * .055,
          alignment: const Alignment(-.32, -.18),
          child: child,
        ),
        child: Image.asset(
          AssetsPathConstants.coastalTrain,
          fit: BoxFit.cover,
          alignment: const Alignment(-.24, -.15),
          excludeFromSemantics: true,
        ),
      ),
      const DecoratedBox(
          decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x950C0D27), Color(0x000C0D27), Color(0x000C0D27), Color(0xDF101325)],
          stops: [0, .32, .60, 1],
        ),
      )),
      SafeArea(
          bottom: false,
          child: Padding(
            padding: wide ? const EdgeInsets.all(36) : const EdgeInsets.fromLTRB(18, 8, 22, 0),
            child: Column(children: [
              if (!wide)
                Row(children: [
                  if (SystemUtil.isMobile)
                    Image.asset(AssetsPathConstants.logo, width: 36, height: 36),
                  const SizedBox(width: 10),
                  const Expanded(
                      child: FittedBox(
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.scaleDown,
                    child: Text('AnimeFlow',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -.9,
                        )),
                  )),
                  if (compact) SizedBox(width: 96, child: _StationLine(step: step)),
                ]),
              if (!wide) const Spacer(),
              if (wide)
                Expanded(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('AnimeFlow',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: (MediaQuery.sizeOf(context).width * .061)
                                  .clamp(48, 96)
                                  .toDouble(),
                              height: 1.1,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -3,
                            )),
                      ),
                    ),
                  ),
                ),
              if (wide) ...[
                _StationLine(step: step),
                const SizedBox(height: 10),
                Row(children: [
                  for (var i = 0; i < stations.length; i++)
                    Expanded(
                        child: Text(
                      stations[i],
                      textAlign: [TextAlign.start, TextAlign.center, TextAlign.end][i],
                      style: TextStyle(
                        color: i == step ? const Color(0xFFFFC581) : Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    )),
                ]),
              ] else if (!compact)
                Padding(
                  padding: const EdgeInsets.only(bottom: 22, left: 4),
                  child: _StationLine(step: step),
                ),
            ]),
          )),
    ]));
  }
}

class _StationLine extends StatelessWidget {
  const _StationLine({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFFFC581);
    return ExcludeSemantics(
        child: Row(children: [
      for (var i = 0; i < 3; i++) ...[
        if (i > 0) Expanded(child: Container(height: 2, color: i <= step ? gold : Colors.white54)),
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: i == step ? 34 : 12,
          height: i == step ? 34 : 12,
          decoration: BoxDecoration(
            color: i <= step ? gold : const Color(0xFF15172A),
            border: Border.all(color: i <= step ? gold : Colors.white, width: 2),
            shape: BoxShape.circle,
          ),
          child: i == step
              ? const FittedBox(
                  child: Padding(
                      padding: EdgeInsets.all(5),
                      child: Icon(Icons.train_rounded, size: 20, color: Color(0xFF17192F))),
                )
              : null,
        ),
      ],
    ]));
  }
}
