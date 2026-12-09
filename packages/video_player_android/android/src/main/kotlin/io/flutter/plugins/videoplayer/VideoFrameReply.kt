// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

package io.flutter.plugins.videoplayer

/** Bridges Pigeon's Kotlin Result callback to the Java player implementations. */
internal object VideoFrameReply {
  @JvmStatic
  fun complete(callback: (Result<NativeVideoFrame?>) -> Unit, frame: NativeVideoFrame?) {
    callback(Result.success(frame))
  }
}
