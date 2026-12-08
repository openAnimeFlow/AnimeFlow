#include "video_texture_sampler.h"

#include <d3d11_4.h>
#include <d3dcompiler.h>
#include <wrl/client.h>

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <exception>
#include <future>

#include "video_output_manager.h"

namespace media_kit_video {
namespace {
using Microsoft::WRL::ComPtr;

constexpr char kShader[] = R"(
Texture2D<float4> source : register(t0);
SamplerState linear_sampler : register(s0);
RWTexture2D<float4> output_texture : register(u0);

[numthreads(8, 8, 1)]
void main(uint3 id : SV_DispatchThreadID) {
  uint width, height;
  output_texture.GetDimensions(width, height);
  if (id.x >= width || id.y >= height) return;
  output_texture[id.xy] = source.SampleLevel(
      linear_sampler, (float2(id.xy) + 0.5) / float2(width, height), 0);
}
)";

enum class Status { pending, submitted, failed };

constexpr size_t kMaxReadbackBytes = 32 * 1024 * 1024;
constexpr size_t kBytesPerPixel = 4;

const ComPtr<ID3DBlob>& ShaderBytecode() {
  static const auto bytecode = [] {
    ComPtr<ID3DBlob> compiled;
    D3DCompile(kShader, sizeof(kShader) - 1, nullptr, nullptr, nullptr, "main",
               "cs_5_0", D3DCOMPILE_OPTIMIZATION_LEVEL3, 0, &compiled, nullptr);
    return compiled;
  }();
  return bytecode;
}

std::optional<std::vector<uint8_t>> ReadBgrx(ID3D11Texture2D* staging,
                                            int width, int height) {
  const auto row_bytes = static_cast<size_t>(width) * kBytesPerPixel;
  ComPtr<ID3D11Device> device;
  ComPtr<ID3D11DeviceContext> immediate;
  staging->GetDevice(&device);
  device->GetImmediateContext(&immediate);
  D3D11_MAPPED_SUBRESOURCE mapped{};
  const auto mapped_result = immediate->Map(
      staging, 0, D3D11_MAP_READ, D3D11_MAP_FLAG_DO_NOT_WAIT, &mapped);
  if (mapped_result == DXGI_ERROR_WAS_STILL_DRAWING) {
    return std::vector<uint8_t>{};
  }
  if (FAILED(mapped_result)) return std::nullopt;
  struct MappedTexture {
    ID3D11DeviceContext* context;
    ID3D11Texture2D* texture;
    ~MappedTexture() { context->Unmap(texture, 0); }
  } mapping{immediate.Get(), staging};

  if (!mapped.pData || mapped.RowPitch < row_bytes) return std::nullopt;
  std::vector<uint8_t> pixels(row_bytes * static_cast<size_t>(height));
  const auto* base = static_cast<const uint8_t*>(mapped.pData);
  for (size_t y = 0; y < static_cast<size_t>(height); ++y) {
    const auto* source = base + y * mapped.RowPitch;
    auto* destination = pixels.data() + y * row_bytes;
    for (size_t x = 0; x < row_bytes; x += kBytesPerPixel) {
      destination[x] = source[x + 2];
      destination[x + 1] = source[x + 1];
      destination[x + 2] = source[x];
      destination[x + 3] = 255;
    }
  }
  return pixels;
}
}  // namespace

struct VideoTextureSampler::Sample {
  Sample(int64_t player, double scale, bool read_pixels)
      : player(player), scale(scale), read_pixels(read_pixels) {}

  bool Downscale(ID3D11Texture2D* source);

  void DropReference() {
    if (references.fetch_sub(1) == 1) {
      delete this;
    }
  }

  const int64_t player;
  const double scale;
  const bool read_pixels;
  std::atomic<int> references{2};
  std::atomic<bool> released{false};
  std::atomic<Status> status{Status::pending};
  std::weak_ptr<D3D11FrameRequestSlot> frame_requests;
  FrameSize size{};
  ComPtr<ID3D11Texture2D> output;
  ComPtr<ID3D11Texture2D> staging;
  ComPtr<ID3D11Fence> fence;
  std::future<std::optional<std::vector<uint8_t>>> pixels;
};

bool VideoTextureSampler::Sample::Downscale(ID3D11Texture2D* source) {
  D3D11_TEXTURE2D_DESC input{};
  source->GetDesc(&input);
  if (input.Width <= 1 || input.Height <= 1) return false;
  size = {
      (std::max)(1, static_cast<int>(std::lround(input.Width * scale))),
      (std::max)(1, static_cast<int>(std::lround(input.Height * scale))),
  };
  if (read_pixels && static_cast<size_t>(size.width) >
                         kMaxReadbackBytes / kBytesPerPixel / size.height) {
    return false;
  }

  ComPtr<ID3D11Device> device;
  ComPtr<ID3D11Device5> fence_device;
  ComPtr<ID3D11DeviceContext> immediate;
  ComPtr<ID3D11DeviceContext4> timeline;
  ComPtr<ID3D11DeviceContext> deferred;
  ComPtr<ID3D11ComputeShader> shader;
  ComPtr<ID3D11ShaderResourceView> input_view;
  ComPtr<ID3D11UnorderedAccessView> output_view;
  ComPtr<ID3D11SamplerState> sampler;
  ComPtr<ID3D11CommandList> commands;

  source->GetDevice(&device);
  device->GetImmediateContext(&immediate);
  if (FAILED(device.As(&fence_device)) || FAILED(immediate.As(&timeline)) ||
      FAILED(fence_device->CreateFence(0, D3D11_FENCE_FLAG_NONE,
                                       IID_PPV_ARGS(&fence)))) {
    return false;
  }

  D3D11_TEXTURE2D_DESC desc{};
  desc.Width = static_cast<UINT>(size.width);
  desc.Height = static_cast<UINT>(size.height);
  desc.MipLevels = 1;
  desc.ArraySize = 1;
  desc.Format = DXGI_FORMAT_R8G8B8A8_UNORM;
  desc.SampleDesc.Count = 1;
  desc.BindFlags = D3D11_BIND_SHADER_RESOURCE | D3D11_BIND_UNORDERED_ACCESS;
  const auto& bytecode = ShaderBytecode();
  if (FAILED(device->CreateTexture2D(&desc, nullptr, &output)) ||
      FAILED(device->CreateDeferredContext(0, &deferred)) ||
      FAILED(device->CreateComputeShader(bytecode->GetBufferPointer(),
                                        bytecode->GetBufferSize(), nullptr,
                                        &shader)) ||
      FAILED(device->CreateShaderResourceView(source, nullptr, &input_view)) ||
      FAILED(device->CreateUnorderedAccessView(output.Get(), nullptr,
                                              &output_view))) {
    return false;
  }

  D3D11_SAMPLER_DESC sampling{};
  sampling.Filter = D3D11_FILTER_MIN_MAG_LINEAR_MIP_POINT;
  sampling.AddressU = sampling.AddressV = sampling.AddressW =
      D3D11_TEXTURE_ADDRESS_CLAMP;
  sampling.ComparisonFunc = D3D11_COMPARISON_NEVER;
  sampling.MaxAnisotropy = 1;
  if (FAILED(device->CreateSamplerState(&sampling, &sampler))) return false;

  deferred->CSSetShader(shader.Get(), nullptr, 0);
  deferred->CSSetShaderResources(0, 1, input_view.GetAddressOf());
  deferred->CSSetUnorderedAccessViews(0, 1, output_view.GetAddressOf(), nullptr);
  deferred->CSSetSamplers(0, 1, sampler.GetAddressOf());
  deferred->Dispatch((desc.Width + 7) / 8, (desc.Height + 7) / 8, 1);
  if (FAILED(deferred->FinishCommandList(FALSE, &commands))) return false;
  if (read_pixels) {
    desc.Usage = D3D11_USAGE_STAGING;
    desc.BindFlags = 0;
    desc.CPUAccessFlags = D3D11_CPU_ACCESS_READ;
    if (FAILED(device->CreateTexture2D(&desc, nullptr, &staging))) return false;
  }
  immediate->ExecuteCommandList(commands.Get(), TRUE);
  if (staging) immediate->CopyResource(staging.Get(), output.Get());
  return SUCCEEDED(timeline->Signal(fence.Get(), 1));
}

void VideoTextureSampler::OnFrame(void* context, ID3D11Texture2D* texture) {
  auto* sample = static_cast<Sample*>(context);
  const bool submitted = texture && !sample->released.load() &&
                         sample->Downscale(texture);
  sample->status.store(submitted ? Status::submitted : Status::failed);
  sample->DropReference();
}

VideoTextureSampler::~VideoTextureSampler() {
  while (!samples_.empty()) {
    Release(samples_.begin()->first);
  }
}

std::optional<int64_t> VideoTextureSampler::Request(
    int64_t player, double scale, bool read_pixels, VideoOutputManager& outputs) {
  for (const auto& entry : samples_) {
    if (entry.second->player == player) return std::nullopt;
  }
  if (!ShaderBytecode()) return std::nullopt;
  auto sample = std::make_unique<Sample>(player, scale, read_pixels);
  const auto id = ++next_id_;
  samples_.emplace(id, sample.get());
  if (outputs.RequestD3D11Frame(player, OnFrame, sample.get(),
                                &sample->frame_requests) !=
      MEDIA_KIT_VIDEO_FRAME_QUEUED) {
    samples_.erase(id);
    return std::nullopt;
  }
  sample.release();
  return id;
}

std::optional<std::vector<uint8_t>> VideoTextureSampler::PollPixels(
    int64_t id, ThreadPool& worker) {
  const auto size = Poll(id);
  if (!size) return std::nullopt;
  if (size->width == 0) return std::vector<uint8_t>{};
  auto& sample = *samples_.at(id);
  if (!sample.staging) return std::nullopt;
  try {
    if (!sample.pixels.valid()) {
      // Keep the resource alive even if Dart releases the lease while queued.
      sample.pixels = worker.Post([staging = sample.staging, size = *size] {
        return ReadBgrx(staging.Get(), size.width, size.height);
      });
    }
    if (sample.pixels.wait_for(std::chrono::milliseconds(0)) !=
        std::future_status::ready) {
      return std::vector<uint8_t>{};
    }
    // A driver can still report WAS_STILL_DRAWING after the fence signals.
    // Retry that staging texture on the next poll without blocking playback.
    return sample.pixels.get();
  } catch (const std::exception&) {
    return std::nullopt;
  }
}

std::optional<VideoTextureSampler::FrameSize> VideoTextureSampler::Poll(
    int64_t id) const {
  const auto entry = samples_.find(id);
  if (entry == samples_.end()) return std::nullopt;
  const auto& sample = *entry->second;
  switch (sample.status.load()) {
    case Status::pending:
      return FrameSize{};
    case Status::failed:
      return std::nullopt;
    case Status::submitted:
      const auto completed = sample.fence->GetCompletedValue();
      if (completed == UINT64_MAX) return std::nullopt;
      return completed >= 1 ? sample.size : FrameSize{};
  }
  return std::nullopt;
}

bool VideoTextureSampler::Acquire(int64_t id, ID3D11Texture2D** texture) const {
  if (!texture) return false;
  *texture = nullptr;
  const auto size = Poll(id);
  if (!size || size->width == 0) return false;
  return SUCCEEDED(samples_.at(id)->output.CopyTo(texture));
}

void VideoTextureSampler::Release(int64_t id) {
  const auto entry = samples_.find(id);
  if (entry == samples_.end()) return;
  auto* sample = entry->second;
  samples_.erase(entry);
  sample->released.store(true);
  const auto slot = sample->frame_requests.lock();
  if (slot && slot->Cancel(OnFrame, sample)) {
    sample->DropReference();
  }
  sample->DropReference();
}

void VideoTextureSampler::ReleasePlayer(int64_t player) {
  for (const auto& entry : samples_) {
    if (entry.second->player == player) {
      Release(entry.first);
      return;
    }
  }
}

}  // namespace media_kit_video
