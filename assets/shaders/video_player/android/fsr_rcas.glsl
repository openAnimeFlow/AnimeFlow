#version 300 es
// MIT License

// Copyright (c) 2021 Advanced Micro Devices, Inc.
// All rights reserved.

// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:

// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.

// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

// mpv MAIN hook adaptation of AMD FidelityFX FSR 1.0:
// https://github.com/GPUOpen-Effects/FidelityFX-FSR/blob/master/ffx-fsr/ffx_fsr1.h

// Shared by mpv and VideoPlayer. Run generate_android_anime4k.dart then generate_ios_anime4k.dart.
// Width and height use output - max(output - 2 * input, 0).

// Generated from assets/shaders/common/FSR_1_0.glsl. Do not edit.
// FSR 1.0 RCAS
precision highp float;
in vec2 vTexCoord;
out vec4 outColor;
precision highp int;
precision highp sampler2D;
uniform sampler2D u_HOOKED;
uniform vec2 s_HOOKED;
#define HOOKED_pos vTexCoord
#define HOOKED_size s_HOOKED
#define HOOKED_pt (vec2(1.0) / s_HOOKED)
#define HOOKED_tex(pos) texture(u_HOOKED, pos)
#define HOOKED_texOff(offset) texture(u_HOOKED, vTexCoord + (offset) / s_HOOKED)


vec3 pixel(ivec2 p) {
    vec2 coord = clamp(vec2(p), vec2(0.0), HOOKED_size - 1.0);
    return HOOKED_tex((coord + 0.5) * HOOKED_pt).rgb;
}

float luma(vec3 c) {
    return dot(c, vec3(0.5, 1.0, 0.5));
}

vec4 hook() {
    ivec2 p = ivec2(HOOKED_pos * HOOKED_size);
    vec3 b = pixel(p + ivec2(0, -1));
    vec3 d = pixel(p + ivec2(-1, 0));
    vec3 e = pixel(p);
    vec3 f = pixel(p + ivec2(1, 0));
    vec3 h = pixel(p + ivec2(0, 1));
    vec3 ring = b + d + f + h;
    vec3 mn = min(min(b, d), min(f, h));
    vec3 mx = max(max(b, d), max(f, h));
    vec3 low = min(mn, e);
    vec3 high = max(mx, e);

    // RCAS noise attenuation for compressed video.
    float peak = max(max(luma(b), luma(d)), max(luma(f), luma(h)));
    float floorY = min(min(luma(b), luma(d)), min(luma(f), luma(h)));
    float rangeY = max(peak, luma(e)) - min(floorY, luma(e));
    float noise = abs(luma(ring) * 0.25 - luma(e)) / max(rangeY, 1e-6);
    float denoise = 1.0 - 0.5 * min(noise, 1.0);

    vec3 hitMin = low / max(4.0 * mx, vec3(1e-6));
    vec3 hitMax = (1.0 - high) / max(4.0 * (1.0 - mn), vec3(1e-6));
    vec3 bound = min(hitMin, hitMax);
    float lobe = -clamp(min(bound.r, min(bound.g, bound.b)), 0.0, 0.1875);
    const float sharpnessStops = 0.2;
    lobe *= exp2(-sharpnessStops) * denoise;
    vec3 color = (e + lobe * ring) / (1.0 + 4.0 * lobe);
    // Avoid bright/dark halos outside the local five-pixel range.
    return vec4(clamp(color, low, high), 1.0);
}
void main() { outColor = hook(); }
