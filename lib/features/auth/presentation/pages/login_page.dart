import 'package:anime_flow/features/auth/auth_api.dart';
import 'package:anime_flow/shared/widgets/login_form.dart';
import 'package:anime_flow/shared/widgets/login_panel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(isLoggedInProvider, (_, next) {
      if (next.value == true && ModalRoute.isCurrentOf(context) == true && context.canPop()) {
        context.pop();
      }
    });

    return Scaffold(
      appBar: AppBar(),
      body: LoginPanel(
        child: LoginForm(
          title: const LoginTitle(),
          onLogin: ref.read(accountControllerProvider).login,
          onAuthorize: () => ref.read(userOAuthControllerProvider.notifier).openOAuthPage(),
        ),
      ),
    );
  }
}
