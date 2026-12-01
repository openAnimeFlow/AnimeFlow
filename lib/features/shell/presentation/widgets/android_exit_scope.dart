import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/core/platform/android_toast.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class AndroidExitScope extends StatefulWidget {
  const AndroidExitScope(
      {super.key, required this.branchIndex, required this.child});

  final int branchIndex;
  final Widget child;

  @override
  State<AndroidExitScope> createState() => _AndroidExitScopeState();
}

class _AndroidExitScopeState extends State<AndroidExitScope> {
  final _sinceBack = Stopwatch();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onInactive: _sinceBack.stop);
  }

  @override
  void didUpdateWidget(AndroidExitScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.branchIndex != widget.branchIndex) _sinceBack.stop();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (ModalRoute.isCurrentOf(context) != true) _sinceBack.stop();
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_sinceBack.isRunning &&
            _sinceBack.elapsed < const Duration(seconds: 2)) {
          _sinceBack.stop();
          SystemNavigator.pop();
          return;
        }
        _sinceBack
          ..reset()
          ..start();
        showAndroidToast(AppLocalizations.of(context).pressBackAgainToExit);
      },
      child: widget.child,
    );
  }
}
