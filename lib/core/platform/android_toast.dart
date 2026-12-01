import 'dart:ui' show runOnPlatformThread;

import 'package:jni/jni.dart';
import 'package:jni_flutter/jni_flutter.dart';

import 'android_toast.g.dart';

Future<void> showAndroidToast(String message) => runOnPlatformThread(() {
      using((arena) {
        final context = androidApplicationContext.as(Context.type,
            releaseOriginal: true)
          ..releasedBy(arena);
        final text = message
            .toJString()
            .as(CharSequence.type, releaseOriginal: true)
          ..releasedBy(arena);
        Toast.makeText$1(context, text, Toast.LENGTH_SHORT)!
          ..releasedBy(arena)
          ..show();
      });
    });
