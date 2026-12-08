// This file is a part of media_kit
// (https://github.com/media-kit/media-kit).
//
// Copyright © 2021 & onwards, Hitesh Kumar Saini <saini123hitesh@gmail.com>.
// All rights reserved.
// Use of this source code is governed by MIT license that can be found in the
// LICENSE file.
#ifndef FLUTTER_PLUGIN_MEDIA_KIT_VIDEO_PLUGIN_C_API_H_
#define FLUTTER_PLUGIN_MEDIA_KIT_VIDEO_PLUGIN_C_API_H_

#include <flutter_plugin_registrar.h>
#include <stdint.h>

#ifdef FLUTTER_PLUGIN_IMPL
#define FLUTTER_PLUGIN_EXPORT __declspec(dllexport)
#else
#define FLUTTER_PLUGIN_EXPORT __declspec(dllimport)
#endif

#if defined(__cplusplus)
extern "C" {
#endif

FLUTTER_PLUGIN_EXPORT void MediaKitVideoPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar);

struct ID3D11Texture2D;

typedef enum MediaKitVideoD3D11FrameRequestResult {
  MEDIA_KIT_VIDEO_FRAME_QUEUED = 0,
  MEDIA_KIT_VIDEO_FRAME_BUSY = 1,
  MEDIA_KIT_VIDEO_FRAME_UNSUPPORTED = 2,
  MEDIA_KIT_VIDEO_FRAME_OUTPUT_UNAVAILABLE = 3,
  MEDIA_KIT_VIDEO_FRAME_INVALID_CALLBACK = 4,
} MediaKitVideoD3D11FrameRequestResult;

// Invoked on the rendering worker after mpv renders and before the frame is
// published to Flutter. The texture is borrowed for the callback only. Enqueue
// GPU work on its D3D11 immediate context before returning. Do not wait, read
// back pixels, call the player, or let the texture escape to another queue.
// A null texture signals output disposal before the requested frame arrived.
typedef void (*MediaKitVideoD3D11FrameCallback)(
    void* user_data, struct ID3D11Texture2D* texture);

// Call on the Flutter platform thread using the native mpv player handle.
// Allows one pending request per output. Keep user_data alive until the
// callback returns or cancellation succeeds.
FLUTTER_PLUGIN_EXPORT MediaKitVideoD3D11FrameRequestResult
MediaKitVideoPluginCApiRequestD3D11Frame(
    int64_t player_handle, MediaKitVideoD3D11FrameCallback callback,
    void* user_data);

// Call on the Flutter platform thread. Returns 1 if the matching pending
// request was removed and will receive no callback, otherwise 0. Use a unique
// callback/user_data pair for each outstanding request.
FLUTTER_PLUGIN_EXPORT int MediaKitVideoPluginCApiCancelD3D11Frame(
    int64_t player_handle, MediaKitVideoD3D11FrameCallback callback,
    void* user_data);

// Resolves a completed Dart VideoTextureFrame lease on the platform thread.
// Returns 1 and an owned COM reference on success. The caller must Release it.
FLUTTER_PLUGIN_EXPORT int MediaKitVideoPluginCApiAcquireVideoTexture(
    int64_t id, struct ID3D11Texture2D** texture);

#if defined(__cplusplus)
}  // extern "C"
#endif

#endif  // FLUTTER_PLUGIN_MEDIA_KIT_VIDEO_PLUGIN_C_API_H_
