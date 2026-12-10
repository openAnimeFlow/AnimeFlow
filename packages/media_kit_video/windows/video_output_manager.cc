// This file is a part of media_kit
// (https://github.com/media-kit/media-kit).
//
// Copyright © 2021 & onwards, Hitesh Kumar Saini <saini123hitesh@gmail.com>.
// All rights reserved.
// Use of this source code is governed by MIT license that can be found in the
// LICENSE file.

#include "video_output_manager.h"

VideoOutputManager::VideoOutputManager(
    flutter::PluginRegistrarWindows* registrar)
    : registrar_(registrar) {}

void VideoOutputManager::Create(
    int64_t handle,
    VideoOutputConfiguration configuration,
    std::function<void(int64_t, int64_t, int64_t)> texture_update_callback) {
  std::thread([=]() {
    std::lock_guard<std::mutex> lock(mutex_);
    if (video_outputs_.find(handle) == video_outputs_.end()) {
      auto instance = std::make_unique<VideoOutput>(
          handle, configuration, registrar_, thread_pool_.get());
      instance->SetTextureUpdateCallback(texture_update_callback);
      video_outputs_.insert(std::make_pair(handle, std::move(instance)));
    }
  }).detach();
}

void VideoOutputManager::SetSize(int64_t handle,
                                std::optional<int64_t> width,
                                std::optional<int64_t> height) {
  std::thread([=]() {
    std::lock_guard<std::mutex> lock(mutex_);
    if (video_outputs_.find(handle) != video_outputs_.end()) {
      video_outputs_[handle]->SetSize(width, height);
    }
  }).detach();
}

void VideoOutputManager::Dispose(int64_t handle,
                                std::function<void()> on_disposed) {
  std::thread([=]() {
    std::lock_guard<std::mutex> lock(mutex_);
    video_outputs_.erase(handle);
    on_disposed();
  }).detach();
}

MediaKitVideoD3D11FrameRequestResult VideoOutputManager::RequestD3D11Frame(
    int64_t handle, MediaKitVideoD3D11FrameCallback callback, void* user_data,
    std::weak_ptr<D3D11FrameRequestSlot>* slot) {
  std::unique_lock<std::mutex> lock(mutex_, std::try_to_lock);
  if (!lock.owns_lock()) {
    return MEDIA_KIT_VIDEO_FRAME_BUSY;
  }
  const auto output = video_outputs_.find(handle);
  if (output == video_outputs_.end()) {
    return MEDIA_KIT_VIDEO_FRAME_OUTPUT_UNAVAILABLE;
  }
  return output->second->RequestD3D11Frame(callback, user_data, slot);
}

bool VideoOutputManager::CancelD3D11Frame(
    int64_t handle, MediaKitVideoD3D11FrameCallback callback, void* user_data) {
  std::unique_lock<std::mutex> lock(mutex_, std::try_to_lock);
  if (!lock.owns_lock()) {
    return false;
  }
  const auto output = video_outputs_.find(handle);
  return output != video_outputs_.end() &&
         output->second->CancelD3D11Frame(callback, user_data);
}

VideoOutputManager::~VideoOutputManager() {
  std::lock_guard<std::mutex> lock(mutex_);
  video_outputs_.clear();
}
