import 'dart:io';

import 'package:jnigen/jnigen.dart';

/// 在项目根目录运行 `dart --packages=.dart_tool/package_config.json tool/jnigen.dart`。
Future<void> main() async {
  final sdk = Platform.environment['ANDROID_HOME'] ??
      Platform.environment['ANDROID_SDK_ROOT'];
  if (sdk == null) throw StateError('Set ANDROID_HOME to the Android SDK.');

  Future<void> generate({
    required String output,
    required List<String> classes,
    required Set<String> methods,
    Set<String> fields = const {},
  }) async {
    await JniGenerator(
      input: Input(
        classes: classes,
        androidSdk: AndroidSdk(sdkRoot: Uri.directory(sdk), versions: [36]),
      ),
      visitors: [
        Visitor(
          classDecl: (c) => c.isIncluded = classes.contains(c.binaryName),
          method: (m) => m.isIncluded = methods.contains(m.name),
          field: (f) => f.isIncluded = fields.contains(f.name),
        ),
      ],
      output: Output(
        dart: DartOutput(
          path: Platform.script.resolve('../$output'),
          structure: OutputStructure.singleFile,
        ),
      ),
    ).generate();
  }

  await generate(
    output: 'lib/core/platform/android_toast.g.dart',
    classes: ['android.widget.Toast'],
    methods: {'makeText', 'show'},
    fields: {'LENGTH_SHORT'},
  );
  await generate(
    output: 'lib/core/network_speed/platform/android_traffic_stats.g.dart',
    classes: ['android.net.TrafficStats', 'android.os.SystemClock'],
    methods: {'getTotalRxBytes', 'getTotalTxBytes', 'elapsedRealtime'},
  );
}
