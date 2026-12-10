// This file is a part of media_kit
// (https://github.com/media-kit/media-kit).
//
// Copyright © 2021 & onwards, Hitesh Kumar Saini <saini123hitesh@gmail.com>.
// All rights reserved.
// Use of this source code is governed by MIT license that can be found in the
// LICENSE file.
#include "include/media_kit_video/media_kit_video_plugin_c_api.h"

#include <flutter/plugin_registrar_windows.h>


#include "media_kit_video_plugin.h"

void MediaKitVideoPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  media_kit_video::MediaKitVideoPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}

MediaKitVideoD3D11FrameRequestResult MediaKitVideoPluginCApiRequestD3D11Frame(
    int64_t player_handle, MediaKitVideoD3D11FrameCallback callback,
    void* user_data) {
  return media_kit_video::MediaKitVideoPlugin::RequestD3D11Frame(
      player_handle, callback, user_data);
}

int MediaKitVideoPluginCApiCancelD3D11Frame(
    int64_t player_handle, MediaKitVideoD3D11FrameCallback callback,
    void* user_data) {
  return media_kit_video::MediaKitVideoPlugin::CancelD3D11Frame(
      player_handle, callback, user_data);
}

int MediaKitVideoPluginCApiAcquireVideoTexture(
    int64_t id, ID3D11Texture2D** texture) {
  return media_kit_video::MediaKitVideoPlugin::AcquireVideoTexture(id, texture);
}
