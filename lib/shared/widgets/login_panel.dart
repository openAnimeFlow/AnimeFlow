import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class LoginPanel extends StatelessWidget {
  const LoginPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class LoginTitle extends StatelessWidget {
  const LoginTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700);
    return Text.rich(
      TextSpan(
        text: l10n.welcomeTo,
        style: style,
        children: [
          TextSpan(text: l10n.loginToManageCollection, style: style?.copyWith(fontSize: 15)),
        ],
      ),
    );
  }
}
