// This file is a part of media_kit
// (https://github.com/media-kit/media-kit).
//
// Copyright © 2021 & onwards, Hitesh Kumar Saini <saini123hitesh@gmail.com>.
// All rights reserved.
// Use of this source code is governed by MIT license that can be found in the
// LICENSE file.
#include "media_kit_video_plugin.h"
#include "utils.h"

#include <Windows.h>

#include <charconv>
#include <cmath>
#include <new>

namespace media_kit_video {

MediaKitVideoPlugin* MediaKitVideoPlugin::instance_ = nullptr;

void MediaKitVideoPlugin::RegisterWithRegistrar(
    flutter::PluginRegistrarWindows* registrar) {
  auto plugin = std::make_unique<MediaKitVideoPlugin>(registrar);
  registrar->AddPlugin(std::move(plugin));
}

MediaKitVideoD3D11FrameRequestResult MediaKitVideoPlugin::RequestD3D11Frame(
    int64_t handle, MediaKitVideoD3D11FrameCallback callback, void* user_data) {
  if (!callback) {
    return MEDIA_KIT_VIDEO_FRAME_INVALID_CALLBACK;
  }
  if (!instance_) {
    return MEDIA_KIT_VIDEO_FRAME_OUTPUT_UNAVAILABLE;
  }
  return instance_->video_output_manager_->RequestD3D11Frame(
      handle, callback, user_data);
}

bool MediaKitVideoPlugin::CancelD3D11Frame(
    int64_t handle, MediaKitVideoD3D11FrameCallback callback, void* user_data) {
  return instance_ && instance_->video_output_manager_->CancelD3D11Frame(
                          handle, callback, user_data);
}

bool MediaKitVideoPlugin::AcquireVideoTexture(int64_t id,
                                              ID3D11Texture2D** texture) {
  return instance_ && instance_->video_texture_sampler_.Acquire(id, texture);
}

MediaKitVideoPlugin::MediaKitVideoPlugin(
    flutter::PluginRegistrarWindows* registrar)
    : registrar_(registrar),
      video_output_manager_(std::make_unique<VideoOutputManager>(registrar)) {
  instance_ = this;
  flutter_window_ =
      ::GetAncestor(registrar->GetView()->GetNativeWindow(), GA_ROOT);
  original_window_proc_ = reinterpret_cast<WNDPROC>(
      ::SetWindowLongPtr(flutter_window_, GWLP_WNDPROC,
                         reinterpret_cast<LONG_PTR>(WindowProcDelegate)));

  channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      registrar->messenger(), "com.alexmercerind/media_kit_video",
      &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler([&](const auto& call, auto result) {
    HandleMethodCall(call, std::move(result));
  });
}

MediaKitVideoPlugin::~MediaKitVideoPlugin() {
  if (!pending_video_frames_.empty()) {
    ::KillTimer(flutter_window_, reinterpret_cast<UINT_PTR>(this));
  }
  if (flutter_window_ && original_window_proc_) {
    ::SetWindowLongPtr(flutter_window_, GWLP_WNDPROC,
                       reinterpret_cast<LONG_PTR>(original_window_proc_));
  }
  if (instance_ == this) {
    instance_ = nullptr;
  }
}

void MediaKitVideoPlugin::RunOnMainThread(std::function<void()> task) {
  if (!flutter_window_) {
    return;
  }

  {
    std::lock_guard<std::mutex> lock(main_thread_tasks_mutex_);
    main_thread_tasks_.push(std::move(task));
  }

  ::PostMessage(flutter_window_, kMainThreadTaskMessage, 0, 0);
}

LRESULT CALLBACK MediaKitVideoPlugin::WindowProcDelegate(HWND hwnd,
                                                         UINT message,
                                                         WPARAM wParam,
                                                         LPARAM lParam) {
  if (message == kMainThreadTaskMessage && instance_) {
    instance_->ProcessMainThreadTasks();
    return 0;
  }

  if (message == WM_TIMER && instance_ && hwnd == instance_->flutter_window_ &&
      wParam == reinterpret_cast<UINT_PTR>(instance_)) {
    instance_->ProcessVideoFrameRequests();
    return 0;
  }

  if (instance_ && instance_->original_window_proc_) {
    return ::CallWindowProc(instance_->original_window_proc_, hwnd, message,
                            wParam, lParam);
  }

  return ::DefWindowProc(hwnd, message, wParam, lParam);
}

void MediaKitVideoPlugin::ProcessMainThreadTasks() {
  std::queue<std::function<void()>> tasks_to_execute;

  {
    std::lock_guard<std::mutex> lock(main_thread_tasks_mutex_);
    tasks_to_execute.swap(main_thread_tasks_);
  }

  while (!tasks_to_execute.empty()) {
    auto task = std::move(tasks_to_execute.front());
    tasks_to_execute.pop();

    try {
      task();
    } catch (...) {
    }
  }
}

void MediaKitVideoPlugin::ProcessVideoFrameRequests() {
  for (auto it = pending_video_frames_.begin();
       it != pending_video_frames_.end();) {
    const auto id = it->first;
    auto& request = it->second;
    const auto size = std::chrono::steady_clock::now() < request.deadline
                          ? video_texture_sampler_.Poll(id)
                          : std::nullopt;
    if (size && size->width == 0) {
      ++it;
      continue;
    }
    std::optional<std::vector<uint8_t>> pixels;
    if (size && request.read_pixels) {
      pixels = video_texture_sampler_.PollPixels(
          id, video_output_manager_->render_worker());
      if (pixels && pixels->empty()) {
        ++it;
        continue;
      }
    }
    const bool read_pixels = request.read_pixels;
    auto result = std::move(request.result);
    it = pending_video_frames_.erase(it);

    if (read_pixels || !size) {
      video_texture_sampler_.Release(id);
    }
    if (size && (!read_pixels || pixels)) {
      try {
        flutter::EncodableMap frame{
            {flutter::EncodableValue("width"),
             flutter::EncodableValue(size->width)},
            {flutter::EncodableValue("height"),
             flutter::EncodableValue(size->height)},
        };
        if (read_pixels) {
          frame.emplace(flutter::EncodableValue("pixels"),
                        flutter::EncodableValue(std::move(*pixels)));
        } else {
          frame.emplace(flutter::EncodableValue("id"),
                        flutter::EncodableValue(id));
        }
        result->Success(flutter::EncodableValue(std::move(frame)));
        continue;
      } catch (const std::bad_alloc&) {
        // Encoding the pixel reply can require an additional buffer.
        video_texture_sampler_.Release(id);
      }
    }
    result->Success();
  }
  if (pending_video_frames_.empty()) {
    ::KillTimer(flutter_window_, reinterpret_cast<UINT_PTR>(this));
  }
}

void MediaKitVideoPlugin::HandleRequestVideoTexture(
    const flutter::EncodableValue* arguments,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  const auto* request = std::get_if<flutter::EncodableMap>(arguments);
  if (!request || !flutter_window_) {
    result->Success();
    return;
  }
  const auto lookup = [&](const char* key) -> const flutter::EncodableValue* {
    const auto it = request->find(flutter::EncodableValue(key));
    return it != request->end() ? &it->second : nullptr;
  };
  const auto* handle = std::get_if<std::string>(lookup("handle"));
  const auto* scale = std::get_if<double>(lookup("scale"));
  const auto* read_pixels = std::get_if<bool>(lookup("readPixels"));
  const auto* timeout_ms = std::get_if<int32_t>(lookup("timeoutMs"));
  if (!handle || !scale || !std::isfinite(*scale) || *scale <= 0 || *scale > 1 ||
      !read_pixels || !timeout_ms || *timeout_ms <= 0) {
    result->Success();
    return;
  }
  int64_t player = 0;
  const auto end = handle->data() + handle->size();
  const auto parsed = std::from_chars(handle->data(), end, player);
  if (parsed.ec != std::errc{} || parsed.ptr != end) {
    result->Success();
    return;
  }

  const auto deadline = std::chrono::steady_clock::now() +
                        std::chrono::milliseconds(*timeout_ms);
  std::optional<int64_t> id;
  try {
    id = video_texture_sampler_.Request(player, *scale, *read_pixels,
                                        *video_output_manager_);
    if (id) {
      auto& pending = pending_video_frames_.try_emplace(*id).first->second;
      if (pending_video_frames_.size() > 1 ||
          ::SetTimer(flutter_window_, reinterpret_cast<UINT_PTR>(this),
                     USER_TIMER_MINIMUM, nullptr)) {
        pending = {std::move(result), deadline, *read_pixels};
        return;
      }
      pending_video_frames_.erase(*id);
    }
  } catch (const std::bad_alloc&) {
    // The sample may already be queued when allocating its reply fails.
  }
  if (id) video_texture_sampler_.Release(*id);
  result->Success();
}

void MediaKitVideoPlugin::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& method_call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  if (method_call.method_name().compare("VideoOutputManager.Create") == 0) {
    auto arguments = std::get<flutter::EncodableMap>(*method_call.arguments());
    const auto library = arguments.find(flutter::EncodableValue("libmpv"));
    if (library == arguments.end() ||
        !std::holds_alternative<std::string>(library->second) ||
        media_kit_mpv_initialize(std::get<std::string>(library->second).c_str()) != 0) {
      result->Error("libmpv", "Could not bind the player's libmpv library.");
      return;
    }
    auto handle =
        std::get<std::string>(arguments[flutter::EncodableValue("handle")]);
    auto configuration = std::get<flutter::EncodableMap>(
        arguments[flutter::EncodableValue("configuration")]);

    auto handle_value = std::stoll(handle);
    auto configuration_value = VideoOutputConfiguration{};

    auto configuration_width =
        std::get<std::string>(configuration[flutter::EncodableValue("width")]);
    auto configuration_height =
        std::get<std::string>(configuration[flutter::EncodableValue("height")]);
    auto configuration_enable_hardware_acceleration = std::get<bool>(
        configuration[flutter::EncodableValue("enableHardwareAcceleration")]);
    if (configuration_width.compare("null") != 0) {
      configuration_value.width =
          static_cast<int64_t>(std::stoll(configuration_width.c_str()));
    }
    if (configuration_height.compare("null") != 0) {
      configuration_value.height =
          static_cast<int64_t>(std::stoll(configuration_height.c_str()));
    }
    configuration_value.enable_hardware_acceleration =
        configuration_enable_hardware_acceleration;

    video_output_manager_->Create(
        handle_value, configuration_value,
        [this, handle = handle_value](auto id, auto width, auto height) {
          RunOnMainThread([=]() {
            channel_->InvokeMethod(
                "VideoOutput.Resize",
                std::make_unique<flutter::EncodableValue>(flutter::EncodableMap{
                    {
                        flutter::EncodableValue("handle"),
                        flutter::EncodableValue(handle),
                    },
                    {
                        flutter::EncodableValue("id"),
                        flutter::EncodableValue(id),
                    },
                    {
                        flutter::EncodableValue("rect"),
                        flutter::EncodableValue(flutter::EncodableMap{
                            {
                                flutter::EncodableValue("left"),
                                flutter::EncodableValue(0),
                            },
                            {
                                flutter::EncodableValue("top"),
                                flutter::EncodableValue(0),
                            },
                            {
                                flutter::EncodableValue("width"),
                                flutter::EncodableValue(width),
                            },
                            {
                                flutter::EncodableValue("height"),
                                flutter::EncodableValue(height),
                            },
                        }),
                    },
                }),
                nullptr);
          });
        });
    result->Success(flutter::EncodableValue(std::monostate{}));
  } else if (method_call.method_name().compare("VideoOutputManager.Dispose") ==
             0) {
    auto arguments = std::get<flutter::EncodableMap>(*method_call.arguments());
    auto handle =
        std::get<std::string>(arguments[flutter::EncodableValue("handle")]);
    auto handle_value = static_cast<int64_t>(std::stoll(handle.c_str()));
    video_texture_sampler_.ReleasePlayer(handle_value);
    auto completion =
        std::shared_ptr<flutter::MethodResult<flutter::EncodableValue>>(std::move(result));
    video_output_manager_->Dispose(handle_value, [this, completion]() {
      RunOnMainThread([completion]() {
        completion->Success(flutter::EncodableValue(std::monostate{}));
      });
    });
  } else if (method_call.method_name().compare("VideoOutputManager.SetSize") ==
             0) {
    auto arguments = std::get<flutter::EncodableMap>(*method_call.arguments());
    auto handle =
        std::get<std::string>(arguments[flutter::EncodableValue("handle")]);
    auto width =
        std::get<std::string>(arguments[flutter::EncodableValue("width")]);
    auto height =
        std::get<std::string>(arguments[flutter::EncodableValue("height")]);
    auto handle_value = static_cast<int64_t>(std::stoll(handle.c_str()));
    auto width_value = std::optional<int64_t>{};
    auto height_value = std::optional<int64_t>{};
    if (width.compare("null") != 0) {
      width_value = static_cast<int64_t>(std::stoll(width.c_str()));
    }
    if (height.compare("null") != 0) {
      height_value = static_cast<int64_t>(std::stoll(height.c_str()));
    }
    video_output_manager_->SetSize(handle_value, width_value, height_value);
    result->Success(flutter::EncodableValue(std::monostate{}));
  } else if (method_call.method_name().compare(
                 "VideoOutputManager.RequestVideoTexture") == 0) {
    HandleRequestVideoTexture(method_call.arguments(), std::move(result));
  } else if (method_call.method_name().compare(
                 "VideoOutputManager.ReleaseVideoTexture") == 0) {
    const auto* id = method_call.arguments();
    if (id && (std::holds_alternative<int32_t>(*id) ||
               std::holds_alternative<int64_t>(*id))) {
      video_texture_sampler_.Release(id->LongValue());
    }
    result->Success();
  } else if (method_call.method_name().compare("Utils.EnterNativeFullscreen") ==
             0) {
    auto window =
        ::GetAncestor(registrar_->GetView()->GetNativeWindow(), GA_ROOT);
    Utils::EnterNativeFullscreen(window);
    result->Success(flutter::EncodableValue(std::monostate{}));
  } else if (method_call.method_name().compare("Utils.ExitNativeFullscreen") ==
             0) {
    auto window =
        ::GetAncestor(registrar_->GetView()->GetNativeWindow(), GA_ROOT);
    Utils::ExitNativeFullscreen(window);
    result->Success(flutter::EncodableValue(std::monostate{}));
  } else {
    result->NotImplemented();
  }
}

}  // namespace media_kit_video
