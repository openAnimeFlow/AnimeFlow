import 'dart:io';

import 'package:jnigen/jnigen.dart';

Future<void> main() async {
  final sdk = Platform.environment['ANDROID_HOME'] ??
      Platform.environment['ANDROID_SDK_ROOT'];
  if (sdk == null) throw StateError('Set ANDROID_HOME to the Android SDK.');
  await JniGenerator(
    input: Input(
      classes: ['android.widget.Toast'],
      androidSdk: AndroidSdk(sdkRoot: Uri.directory(sdk), versions: [36]),
    ),
    visitors: [
      Visitor(
        classDecl: (c) => c.isIncluded = c.binaryName == 'android.widget.Toast',
        method: (m) => m.isIncluded = m.name == 'makeText' || m.name == 'show',
        field: (f) => f.isIncluded = f.name == 'LENGTH_SHORT',
      ),
    ],
    output: Output(
      dart: DartOutput(
        path: Platform.script
            .resolve('../lib/core/platform/android_toast.g.dart'),
        structure: OutputStructure.singleFile,
      ),
    ),
  ).generate();
}
