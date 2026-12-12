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
//!DESC FSR 1.0 EASU
//!HOOK MAIN
//!BIND HOOKED
//!WHEN OUTPUT.w MAIN.w 1.15 * > OUTPUT.h MAIN.h 1.15 * > *
//!WIDTH OUTPUT.w OUTPUT.w MAIN.w 2 * - OUTPUT.w MAIN.w 2 * > * -
//!HEIGHT OUTPUT.h OUTPUT.h MAIN.h 2 * - OUTPUT.h MAIN.h 2 * > * -

vec3 pixel(ivec2 p) {
    vec2 coord = clamp(vec2(p), vec2(0.0), HOOKED_size - 1.0);
    return HOOKED_tex((coord + 0.5) * HOOKED_pt).rgb;
}

float luma(vec3 c) {
    return dot(c, vec3(0.5, 1.0, 0.5));
}

// Blend edge direction and reversal confidence at the four nearest texels.
void edge(inout vec2 dir, inout float strength, float weight,
          float up, float left, float center, float right, float down) {
    vec2 lo = vec2(left, up);
    vec2 hi = vec2(right, down);
    vec2 delta = hi - lo;
    vec2 span = max(abs(hi - center), abs(center - lo));
    vec2 ratio = min(abs(delta) / max(span, vec2(1e-6)), vec2(1.0));
    dir += weight * delta;
    strength += weight * dot(ratio, ratio);
}

// Windowed polynomial approximation of the elliptical Lanczos filter.
vec4 tap(vec2 offset, vec3 color, vec2 dir, vec2 axis, float lob, float limit) {
    vec2 v = vec2(dot(offset, dir), dot(offset, vec2(-dir.y, dir.x))) * axis;
    float d2 = min(dot(v, v), limit);
    float a = (2.0 / 5.0) * d2 - 1.0;
    float b = lob * d2 - 1.0;
    float weight = (1.5625 * a * a - 0.5625) * b * b;
    return vec4(color, 1.0) * weight;
}

vec4 hook() {
    // Interpolated UV already includes the output pixel center and scale.
    vec2 pos = HOOKED_pos * HOOKED_size - 0.5;
    ivec2 p = ivec2(floor(pos));
    vec2 t = fract(pos);
    //   b c
    // e f g h
    // i j k l
    //   n o
    vec3 f = pixel(p);
    vec3 g = pixel(p + ivec2(1, 0));
    vec3 j = pixel(p + ivec2(0, 1));
    vec3 k = pixel(p + ivec2(1, 1));
    vec3 low = min(min(f, g), min(j, k));
    vec3 high = max(max(f, g), max(j, k));
    // EASU clamps to this box. Skip the outer eight reads on flat fills.
    if (all(lessThanEqual(high - low, vec3(1.0 / 255.0)))) {
        return vec4(mix(mix(f, g, t.x), mix(j, k, t.x), t.y), 1.0);
    }

    vec3 b = pixel(p + ivec2(0, -1));
    vec3 c = pixel(p + ivec2(1, -1));
    vec3 e = pixel(p + ivec2(-1, 0));
    vec3 h = pixel(p + ivec2(2, 0));
    vec3 i = pixel(p + ivec2(-1, 1));
    vec3 l = pixel(p + ivec2(2, 1));
    vec3 n = pixel(p + ivec2(0, 2));
    vec3 o = pixel(p + ivec2(1, 2));
    vec2 dir = vec2(0.0);
    float strength = 0.0;
    vec2 s = 1.0 - t;
    edge(dir, strength, s.x * s.y, luma(b), luma(e), luma(f), luma(g), luma(j));
    edge(dir, strength, t.x * s.y, luma(c), luma(f), luma(g), luma(h), luma(k));
    edge(dir, strength, s.x * t.y, luma(f), luma(i), luma(j), luma(k), luma(n));
    edge(dir, strength, t.x * t.y, luma(g), luma(j), luma(k), luma(l), luma(o));

    float d2 = dot(dir, dir);
    dir = d2 < 1.0 / 32768.0 ? vec2(1.0, 0.0) : dir * inversesqrt(d2);
    strength = 0.25 * strength * strength;
    float stretch = 1.0 / max(abs(dir.x), abs(dir.y));
    vec2 axis = mix(vec2(1.0), vec2(stretch, 0.5), strength);
    float lob = mix(0.5, 0.21, strength);
    float limit = 1.0 / lob;
    vec4 sum = vec4(0.0);
    sum += tap(vec2( 0.0, -1.0) - t, b, dir, axis, lob, limit);
    sum += tap(vec2( 1.0, -1.0) - t, c, dir, axis, lob, limit);
    sum += tap(vec2(-1.0,  0.0) - t, e, dir, axis, lob, limit);
    sum += tap(vec2( 0.0,  0.0) - t, f, dir, axis, lob, limit);
    sum += tap(vec2( 1.0,  0.0) - t, g, dir, axis, lob, limit);
    sum += tap(vec2( 2.0,  0.0) - t, h, dir, axis, lob, limit);
    sum += tap(vec2(-1.0,  1.0) - t, i, dir, axis, lob, limit);
    sum += tap(vec2( 0.0,  1.0) - t, j, dir, axis, lob, limit);
    sum += tap(vec2( 1.0,  1.0) - t, k, dir, axis, lob, limit);
    sum += tap(vec2( 2.0,  1.0) - t, l, dir, axis, lob, limit);
    sum += tap(vec2( 0.0,  2.0) - t, n, dir, axis, lob, limit);
    sum += tap(vec2( 1.0,  2.0) - t, o, dir, axis, lob, limit);
    return vec4(clamp(sum.rgb / max(sum.a, 1e-6), low, high), 1.0);
}

//!DESC FSR 1.0 RCAS
//!HOOK MAIN
//!BIND HOOKED
//!WHEN 1 OUTPUT.w MAIN.w < - 1 OUTPUT.h MAIN.h < - *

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
