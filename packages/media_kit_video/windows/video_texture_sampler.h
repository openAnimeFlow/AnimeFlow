#ifndef VIDEO_TEXTURE_SAMPLER_H_
#define VIDEO_TEXTURE_SAMPLER_H_

#include <d3d11.h>

#include <cstdint>
#include <optional>
#include <unordered_map>
#include <vector>

class ThreadPool;
class VideoOutputManager;

namespace media_kit_video {

class VideoTextureSampler {
 public:
  struct FrameSize {
    int width;
    int height;
  };

  ~VideoTextureSampler();
  std::optional<int64_t> Request(int64_t player, double scale, bool read_pixels,
                                 VideoOutputManager& outputs);
  // Null means failed or released. Zero dimensions indicate a pending frame.
  std::optional<FrameSize> Poll(int64_t id) const;
  // Null means unavailable. An empty buffer means readback is still pending.
  std::optional<std::vector<uint8_t>> PollPixels(int64_t id, ThreadPool& worker);
  bool Acquire(int64_t id, ID3D11Texture2D** texture) const;
  void Release(int64_t id);
  void ReleasePlayer(int64_t player);

 private:
  struct Sample;
  static void OnFrame(void* context, ID3D11Texture2D* texture);

  // The registry is accessed only from the platform thread.
  int64_t next_id_ = 0;
  std::unordered_map<int64_t, Sample*> samples_;
};

}  // namespace media_kit_video

#endif  // VIDEO_TEXTURE_SAMPLER_H_
