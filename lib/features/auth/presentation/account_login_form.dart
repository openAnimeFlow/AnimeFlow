import 'package:anime_flow/core/network/clients/flow_client.dart';
import 'package:anime_flow/features/auth/auth_api.dart';
import 'package:anime_flow/shared/widgets/login_form.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AccountLoginForm extends ConsumerWidget {
  const AccountLoginForm({super.key, this.showHeading = true, this.onSubmitting});

  final bool showHeading;
  final ValueChanged<bool>? onSubmitting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LoginForm(
      showHeading: showHeading,
      onSubmitting: onSubmitting,
      onLogin: (email, password) async {
        try {
          await ref.read(accountControllerProvider).login(email: email, password: password);
        } on AnimeFlowApiException catch (error) {
          throw error.message;
        }
      },
      onAuthorize: () => ref.read(userOAuthControllerProvider.notifier).openOAuthPage(),
    );
  }
}
