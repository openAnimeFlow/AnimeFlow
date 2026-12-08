// This file is a part of media_kit
// (https://github.com/media-kit/media-kit).
//
// Copyright © 2021 & onwards, Hitesh Kumar Saini <saini123hitesh@gmail.com>.
// All rights reserved.
// Use of this source code is governed by MIT license that can be found in the
// LICENSE file.
#ifndef MEDIA_KIT_VIDEO_PLUGIN_H_
#define MEDIA_KIT_VIDEO_PLUGIN_H_

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <Windows.h>
#include <chrono>
#include <functional>
#include <queue>
#include <mutex>
#include <unordered_map>

#include "video_output_manager.h"
#include "video_texture_sampler.h"

namespace media_kit_video {

class MediaKitVideoPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows* registrar);
  static MediaKitVideoD3D11FrameRequestResult RequestD3D11Frame(
      int64_t handle, MediaKitVideoD3D11FrameCallback callback, void* user_data);
  static bool CancelD3D11Frame(int64_t handle,
                               MediaKitVideoD3D11FrameCallback callback,
                               void* user_data);
  static bool AcquireVideoTexture(int64_t id, ID3D11Texture2D** texture);

  MediaKitVideoPlugin(flutter::PluginRegistrarWindows* registrar);

  virtual ~MediaKitVideoPlugin();

  MediaKitVideoPlugin(const MediaKitVideoPlugin&) = delete;
  MediaKitVideoPlugin& operator=(const MediaKitVideoPlugin&) = delete;

 private:
  static constexpr UINT kMainThreadTaskMessage = WM_USER + 1001;

  struct PendingVideoFrame {
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result;
    std::chrono::steady_clock::time_point deadline;
    bool read_pixels;
  };

  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue>& method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
  void HandleRequestVideoTexture(
      const flutter::EncodableValue* arguments,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

  void RunOnMainThread(std::function<void()> task);
  static LRESULT CALLBACK WindowProcDelegate(HWND hwnd, UINT message, WPARAM wParam, LPARAM lParam);
  void ProcessMainThreadTasks();
  void ProcessVideoFrameRequests();

  flutter::PluginRegistrarWindows* registrar_ = nullptr;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_ =
      nullptr;
  std::unique_ptr<VideoOutputManager> video_output_manager_ = nullptr;
  VideoTextureSampler video_texture_sampler_;
  std::unordered_map<int64_t, PendingVideoFrame> pending_video_frames_;
  HWND flutter_window_ = nullptr;
  WNDPROC original_window_proc_ = nullptr;
  std::queue<std::function<void()>> main_thread_tasks_;
  std::mutex main_thread_tasks_mutex_;
  static MediaKitVideoPlugin* instance_;
};

}  // namespace media_kit_video

#endif  // MEDIA_KIT_VIDEO_PLUGIN_H_
