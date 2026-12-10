// This file is a part of media_kit (https://github.com/media-kit/media-kit).
// Use of this source code is governed by the MIT license in the LICENSE file.

#ifndef MEDIA_KIT_VIDEO_FRAME_H_
#define MEDIA_KIT_VIDEO_FRAME_H_

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <vector>

struct VideoFrame {
  int width = 0;
  int height = 0;
  std::vector<uint8_t> pixels;
};

inline bool video_frame_fits(int width, int height) {
  constexpr int64_t max_pixels = 32 * 1024 * 1024 / 4;
  return width > 0 && height > 0 &&
         static_cast<int64_t>(width) * height <= max_pixels;
}

inline VideoFrame video_frame_scaled(int width, int height, double scale) {
  if (width <= 0 || height <= 0 || !std::isfinite(scale) || scale <= 0 ||
      scale > 1) return {};
  return {std::max(1, static_cast<int>(std::lround(width * scale))),
          std::max(1, static_cast<int>(std::lround(height * scale))), {}};
}

// rgb0 and RGBA share the same RGB byte order. The fourth byte is ignored.
inline void video_frame_copy_bgrx(const uint8_t* source, int width, int height,
                                  VideoFrame& frame) {
  frame.pixels.resize(static_cast<size_t>(frame.width) * frame.height * 4);
  auto* destination = frame.pixels.data();
  for (int y = 0; y < frame.height; ++y) {
    const auto row = static_cast<int64_t>(y) * height / frame.height * width;
    for (int x = 0; x < frame.width; ++x) {
      const auto column = static_cast<int64_t>(x) * width / frame.width;
      const auto* pixel = source + (row + column) * 4;
      *destination++ = pixel[2];
      *destination++ = pixel[1];
      *destination++ = pixel[0];
      *destination++ = 0xff;
    }
  }
}

#endif  // MEDIA_KIT_VIDEO_FRAME_H_
