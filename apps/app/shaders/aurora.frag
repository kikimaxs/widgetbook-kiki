#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform float uPulse;
uniform float uAlarm;
uniform float uBurst;

out vec4 fragColor;

const float horizon = 0.64;

float hash(vec2 p) {
  p = fract(p * vec2(123.34, 345.45));
  p += dot(p, p + 34.345);
  return fract(p.x * p.y);
}

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
             mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float ridge(float x, float seed, float scale) {
  float height = 0.0;
  float weight = 0.6;
  float frequency = scale;
  for (int i = 0; i < 4; i++) {
    float n = noise(vec2(x * frequency + seed, seed));
    height += weight * (1.0 - abs(n * 2.0 - 1.0));
    frequency *= 2.2;
    weight *= 0.48;
  }
  return height;
}

vec3 curtain(float x, float y, float wide, float layer, vec3 color) {
  float drift = uTime * (0.04 + 0.025 * layer);
  float base = horizon - 0.2 - 0.09 * layer + 0.06 * sin(x * 5.0 + layer * 2.1 + uTime * 0.2);
  float fold = wide + 0.05 * sin(y * 9.0 + layer * 4.0 + uTime * 0.3);
  float streak = noise(vec2(fold * (22.0 + 11.0 * layer) + drift * 9.0, layer * 7.0));
  float fine = noise(vec2(fold * 75.0 - drift * 14.0, layer * 13.0));
  streak = 0.12 + 1.15 * streak * streak * (0.55 + 0.7 * fine);
  float sway = 0.7 + 0.3 * noise(vec2(wide * 2.5 - drift * 3.0, layer * 3.0));
  float above = max(base - y, 0.0);
  float below = max(y - base, 0.0);
  float shape = exp(-above * 5.0) * exp(-below * 38.0) * (1.0 + 0.9 * exp(-above * 40.0));
  return color * streak * sway * shape;
}

vec3 sky(vec2 uv) {
  float wide = uv.x * uSize.x / uSize.y;
  float y = uv.y;
  vec3 top = mix(vec3(0.05, 0.06, 0.16), vec3(0.17, 0.08, 0.11), uAlarm);
  vec3 low = mix(vec3(0.09, 0.2, 0.28), vec3(0.32, 0.16, 0.14), uAlarm);
  vec3 color = mix(top, low, smoothstep(0.0, horizon, y));

  color += curtain(uv.x, y, wide, 0.0, mix(vec3(0.18, 1.0, 0.62), vec3(1.0, 0.34, 0.36), uAlarm)) * 0.95;
  color += curtain(uv.x, y, wide, 1.0, mix(vec3(0.2, 0.7, 0.85), vec3(1.0, 0.6, 0.28), uAlarm)) * 0.6;
  color += curtain(uv.x, y, wide, 2.0, mix(vec3(0.62, 0.35, 0.85), vec3(0.85, 0.5, 0.25), uAlarm)) * 0.55;

  if (uPulse > 0.0) {
    float rise = (y - horizon * (1.0 - uPulse)) * 5.0;
    float across = (uv.x - 0.5) * uSize.x / uSize.y * 2.2;
    color += vec3(0.7, 0.5, 1.0) * exp(-rise * rise - across * across) * (1.0 - uPulse) * 1.3;
  }

  if (uBurst > 0.0) {
    float stripe = noise(vec2(wide * 22.0 + uTime * 0.6, 3.0));
    vec3 hue = 0.62 + 0.38 * cos(6.2831 * (noise(vec2(wide * 7.0, 11.0)) * 1.8 + vec3(0.0, 0.33, 0.67)));
    float glow = exp(-abs(y - horizon * 0.72) * 3.2);
    color += uBurst * (hue * (0.25 + stripe * stripe) * 0.85 + vec3(0.45) * glow * glow);
  }

  vec2 grid = vec2(wide, y) * 70.0;
  vec2 cell = floor(grid);
  vec2 spot = vec2(hash(cell + 7.0), hash(cell + 13.0)) * 0.6 + 0.2;
  float star = step(0.975, hash(cell)) * smoothstep(0.14, 0.03, length(fract(grid) - spot));
  color += star * (0.6 + 0.35 * sin(uTime * 2.0 + hash(cell + 3.0) * 6.28)) * (1.0 - y / horizon);
  return color;
}

float summit(float x, float center, float height, float halfWidth) {
  return height * pow(max(1.0 - abs(x - center) / halfWidth, 0.0), 1.35);
}

vec3 land(vec2 uv, vec3 behind) {
  float wide = uv.x * uSize.x / uSize.y;
  float edge = 1.5 / uSize.y;
  float aspect = uSize.x / uSize.y;
  float jag = ridge(wide, 7.0, 14.0) - 0.6;

  float farTop = horizon - 0.015 - 0.1 * ridge(wide, 4.0, 4.5) * ridge(wide, 8.0, 1.7);
  vec3 far = mix(vec3(0.3, 0.4, 0.5), behind, 0.3);
  far += vec3(0.3, 0.32, 0.34) * smoothstep(farTop + 0.04, farTop, uv.y);
  vec3 color = mix(behind, far, smoothstep(farTop - edge, farTop + edge, uv.y));

  float peaks = max(summit(wide, aspect * 0.64, 0.21, 0.17), summit(wide, aspect * 0.71, 0.13, 0.13));
  peaks = max(peaks, summit(wide, aspect * 0.16, 0.12, 0.2));
  peaks = max(peaks, summit(wide, aspect * 0.88, 0.1, 0.18));
  float nearTop = horizon + 0.008 - max(peaks, 0.04 * ridge(wide, 19.0, 3.0)) - 0.03 * jag;
  float depth = uv.y - nearTop;
  float facet = noise(vec2(wide * 34.0 + uv.y * 30.0, uv.y * 14.0));
  float snow = smoothstep(0.09, 0.0, depth + 0.06 * (facet - 0.5));
  vec3 rock = vec3(0.07, 0.1, 0.16) + 0.08 * noise(vec2(wide * 60.0, uv.y * 40.0));
  vec3 white = mix(vec3(0.38, 0.47, 0.6), vec3(0.78, 0.85, 0.92), smoothstep(0.35, 0.65, facet));
  vec3 near = mix(rock, white, snow);
  return mix(color, near, smoothstep(nearTop - edge, nearTop + edge, uv.y));
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  vec3 color;
  if (uv.y <= horizon) {
    color = land(uv, sky(uv));
  } else {
    float depth = uv.y - horizon;
    vec2 mirrored = vec2(uv.x + sin(uv.y * 160.0 + uTime * 1.8) * 0.007 * (depth * 5.0), horizon - depth * 0.95);
    color = land(mirrored, sky(mirrored)) * (0.66 - depth * 0.55);
    color += vec3(0.12) * smoothstep(0.82, 1.0, noise(vec2(uv.x * 140.0, uv.y * 420.0 - uTime * 3.0))) * depth;
  }
  fragColor = vec4(color, 1.0);
}
