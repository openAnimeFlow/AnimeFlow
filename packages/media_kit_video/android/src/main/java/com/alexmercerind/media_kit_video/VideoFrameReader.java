package com.alexmercerind.media_kit_video;

import android.graphics.Bitmap;
import android.os.Build;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.Looper;
import android.util.Log;
import android.view.PixelCopy;
import android.view.Surface;

import androidx.annotation.RequiresApi;

final class VideoFrameReader {
    private static final String TAG = "VideoFrameReader";
    private static final int MAX_PIXEL_BYTES = 32 * 1024 * 1024;
    private final Handler main = new Handler(Looper.getMainLooper());
    private Source source;
    private HandlerThread thread;
    private boolean busy;
    private boolean closed;

    synchronized void setSource(Surface surface, int width, int height) {
        if (!closed) {
            source = surface == null ? null : new Source(surface, width, height);
        }
    }

    synchronized void read(double scale, Completion completion) {
        final Source current = source;
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N || busy || current == null ||
                current.width <= 1 || current.height <= 1 || !current.surface.isValid() ||
                !Double.isFinite(scale) || scale <= 0 || scale > 1) {
            completion.complete(null);
            return;
        }
        final int width = Math.max(1, (int) Math.round(current.width * scale));
        final int height = Math.max(1, (int) Math.round(current.height * scale));
        if ((long) width * height > MAX_PIXEL_BYTES / 4) {
            completion.complete(null);
            return;
        }
        if (thread == null) {
            thread = new HandlerThread("media_kit_video frame reader");
            thread.start();
        }
        busy = true;
        final Handler worker = new Handler(thread.getLooper());
        if (!worker.post(() -> copy(current, width, height, worker, completion))) {
            busy = false;
            thread = null;
            completion.complete(null);
        }
    }

    synchronized void close() {
        source = null;
        closed = true;
        stopIfIdle();
    }

    @RequiresApi(Build.VERSION_CODES.N)
    private void copy(Source current, int width, int height, Handler worker, Completion completion) {
        Bitmap target = null;
        try {
            target = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888);
            final Bitmap bitmap = target;
            PixelCopy.request(current.surface, bitmap,
                    status -> onCopyFinished(current, completion, bitmap, status), worker);
        } catch (RuntimeException | OutOfMemoryError error) {
            // The video surface may disappear between submission and readback.
            if (target != null) target.recycle();
            Log.d(TAG, "Video frame copy unavailable", error);
            complete(current, completion, null);
        }
    }

    private void onCopyFinished(Source current, Completion completion, Bitmap bitmap, int status) {
        Frame frame = null;
        try {
            if (status == PixelCopy.SUCCESS) {
                frame = new Frame(bitmap.getWidth(), bitmap.getHeight(), toBgrx(bitmap));
            }
        } catch (RuntimeException | OutOfMemoryError error) {
            Log.d(TAG, "Unable to read video frame pixels", error);
            frame = null;
        } finally {
            bitmap.recycle();
            complete(current, completion, frame);
        }
    }

    private void complete(Source current, Completion completion, Frame frame) {
        main.post(() -> {
            final boolean valid;
            synchronized (this) {
                busy = false;
                valid = source == current;
                stopIfIdle();
            }
            completion.complete(valid ? frame : null);
        });
    }

    private void stopIfIdle() {
        if (closed && !busy && thread != null) {
            thread.quitSafely();
            thread = null;
        }
    }

    private static byte[] toBgrx(Bitmap bitmap) {
        final int width = bitmap.getWidth();
        final int height = bitmap.getHeight();
        final int[] row = new int[width];
        final byte[] pixels = new byte[width * height * 4];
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

    interface Completion {
        void complete(Frame frame);
    }

    static final class Frame {
        final int width;
        final int height;
        final byte[] pixels;

        Frame(int width, int height, byte[] pixels) {
            this.width = width;
            this.height = height;
            this.pixels = pixels;
        }
    }

    private static final class Source {
        final Surface surface;
        final int width;
        final int height;

        Source(Surface surface, int width, int height) {
            this.surface = surface;
            this.width = width;
            this.height = height;
        }
    }
}
