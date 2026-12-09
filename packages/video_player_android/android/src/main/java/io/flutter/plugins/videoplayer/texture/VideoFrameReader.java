// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

package io.flutter.plugins.videoplayer.texture;

import android.graphics.Bitmap;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.Looper;
import android.util.Log;
import android.view.PixelCopy;
import android.view.Surface;
import androidx.annotation.Nullable;
import io.flutter.plugins.videoplayer.NativeVideoFrame;
import java.util.function.Consumer;

/** Serial, on-demand readback from the Surface already used for playback. */
final class VideoFrameReader {
  private static final String TAG = "VideoFrameReader";
  private static final int MAX_PIXELS = 8 * 1024 * 1024;
  private final Handler main = new Handler(Looper.getMainLooper());
  @Nullable private HandlerThread thread;
  private boolean busy;

  void read(
      Surface surface,
      int width,
      int height,
      double scale,
      long positionMs,
      Consumer<NativeVideoFrame> completion) {
    if (busy
        || !surface.isValid()
        || width <= 0
        || height <= 0
        || !Double.isFinite(scale)
        || scale <= 0
        || scale > 1) {
      completion.accept(null);
      return;
    }
    int targetWidth = Math.max(1, (int) Math.round(width * scale));
    int targetHeight = Math.max(1, (int) Math.round(height * scale));
    if ((long) targetWidth * targetHeight > MAX_PIXELS) {
      completion.accept(null);
      return;
    }

    if (thread == null) {
      thread = new HandlerThread("video_player frame reader");
      thread.start();
    }
    Handler worker = new Handler(thread.getLooper());
    busy = true;
    if (!worker.post(
        () -> copy(surface, targetWidth, targetHeight, positionMs, worker, completion))) {
      busy = false;
      close();
      completion.accept(null);
    }
  }

  void close() {
    // Let the current PixelCopy callback recycle its bitmap before quitting the looper.
    if (!busy && thread != null) {
      thread.quitSafely();
      thread = null;
    }
  }

  private void copy(
      Surface surface,
      int width,
      int height,
      long positionMs,
      Handler worker,
      Consumer<NativeVideoFrame> completion) {
    Bitmap target = null;
    try {
      target = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888);
      Bitmap bitmap = target;
      PixelCopy.request(
          surface,
          bitmap,
          status -> {
            NativeVideoFrame frame = null;
            try {
              if (status == PixelCopy.SUCCESS) {
                frame = new NativeVideoFrame(width, height, toBgrx(bitmap), positionMs);
              }
            } catch (RuntimeException | OutOfMemoryError failure) {
              Log.d(TAG, "Cannot read copied video frame", failure);
            } finally {
              bitmap.recycle();
              finish(completion, frame);
            }
          },
          worker);
    } catch (RuntimeException | OutOfMemoryError failure) {
      if (target != null) target.recycle();
      Log.d(TAG, "Cannot copy the current video surface", failure);
      finish(completion, null);
    }
  }

  private void finish(Consumer<NativeVideoFrame> completion, @Nullable NativeVideoFrame frame) {
    main.post(
        () -> {
          busy = false;
          completion.accept(frame);
        });
  }

  private static byte[] toBgrx(Bitmap bitmap) {
    int width = bitmap.getWidth();
    int height = bitmap.getHeight();
    int[] row = new int[width];
    byte[] pixels = new byte[width * height * 4];
    int offset = 0;
    for (int y = 0; y < height; y++) {
      bitmap.getPixels(row, 0, width, 0, y, width, 1);
      for (int argb : row) {
        pixels[offset++] = (byte) argb;
        pixels[offset++] = (byte) (argb >>> 8);
        pixels[offset++] = (byte) (argb >>> 16);
        pixels[offset++] = (byte) 0xff;
      }
    }
    return pixels;
  }
}
