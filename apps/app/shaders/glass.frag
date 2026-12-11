#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec4 uPill;
uniform vec4 uB0;
uniform vec4 uB1;
uniform vec4 uB2;
uniform vec4 uB3;
uniform vec3 uColor;
uniform float uFillFrom;
uniform float uFillTo;
uniform float uTint;
uniform float uLine;
uniform float uRaised;
uniform float uSmooth;
uniform float uShine;
uniform float uGlow;

out vec4 fragColor;

float capsule(vec2 p, vec4 s) {
  if (s.z <= 0.0 || s.w <= 0.0) return 10000.0;
  float r = min(s.z, s.w);
  vec2 q = abs(p - s.xy) - s.zw + r;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

float merge(float a, float b) {
  float h = clamp(0.5 + 0.5 * (b - a) / uSmooth, 0.0, 1.0);
  return mix(b, a, h) - uSmooth * h * (1.0 - h);
}

float shape(vec2 p) {
  float d = capsule(p, uPill);
  d = merge(d, capsule(p, uB0));
  d = merge(d, capsule(p, uB1));
  d = merge(d, capsule(p, uB2));
  return merge(d, capsule(p, uB3));
}

void main() {
  vec2 p = FlutterFragCoord().xy;
  float d = shape(p);

  vec2 e = vec2(0.8, 0.0);
  vec2 n = vec2(shape(p + e.xy) - shape(p - e.xy), shape(p + e.yx) - shape(p - e.yx));
  n = length(n) > 0.0001 ? normalize(n) : vec2(0.0, -1.0);

  float pill = capsule(p, uPill);
  float blob = capsule(p, uB0);
  vec4 own = uB0;
  float next = capsule(p, uB1);
  if (next < blob) { blob = next; own = uB1; }
  next = capsule(p, uB2);
  if (next < blob) { blob = next; own = uB2; }
  next = capsule(p, uB3);
  if (next < blob) { blob = next; own = uB3; }
  float chip = uRaised * clamp(0.5 + 0.5 * (pill - blob) / 20.0, 0.0, 1.0);
  if (chip <= 0.5) own = uPill;
  float v = clamp((p.y - own.y + own.w) / (2.0 * own.w), 0.0, 1.0);

  vec3 pillColor = mix(vec3(0.095, 0.098, 0.118), vec3(0.050, 0.053, 0.064), v);
  vec3 chipColor = mix(vec3(0.158, 0.162, 0.185), vec3(0.112, 0.116, 0.138), v);
  float u = clamp((p.x - uPill.x + uPill.z) / (2.0 * uPill.z), 0.0, 1.0);
  vec3 tone = uColor * mix(1.08, 0.90, u) + 0.045 * (1.0 - v);

  float filled = 0.0;
  if (uFillTo > uFillFrom) {
    float soft = uLine > 0.0 ? 1.5 : 16.0;
    filled = smoothstep(uFillFrom - soft, uFillFrom + soft, p.x) * (1.0 - smoothstep(uFillTo - soft, uFillTo + soft, p.x));
  }
  vec3 color = mix(mix(pillColor, tone, filled * uTint), chipColor, chip);

  float line = (p.x - uFillTo) / 1.2;
  float halo = (p.x - uFillTo) / 9.0;
  color += uLine * (0.55 * exp(-line * line) + 0.22 * exp(-halo * halo) * uColor) * step(uFillFrom, uFillTo);

  float top = clamp(-n.y, 0.0, 1.0);
  float bottom = clamp(n.y, 0.0, 1.0);
  float rim = 1.0 - smoothstep(0.4, 2.2, -d);
  vec3 rimColor = mix(vec3(0.150, 0.156, 0.185), vec3(0.370, 0.385, 0.450), top);
  rimColor = mix(rimColor, vec3(0.260, 0.270, 0.330), bottom * 0.6);
  rimColor = mix(rimColor, uColor * 1.35 + 0.08, filled * uTint * (1.0 - chip) * 0.75);
  color = mix(color, rimColor, rim);
  color += 0.035 * top * (1.0 - smoothstep(0.0, 14.0, -d));

  float x = mix(uB0.x - uB0.z, uB0.x + uB0.z, uShine);
  float streak = (p.x - x - (p.y - uB0.y) * 0.4) / 8.0;
  color += 0.42 * sin(3.14159 * uShine) * exp(-streak * streak) * chip;

  vec2 neck = vec2(uB0.x, (uB0.y + uB0.w + uPill.y - uPill.w) * 0.5);
  vec2 g = (p - neck) / vec2(20.0, 12.0);
  vec3 glow = (uColor + 0.1) * 0.7 * uGlow * exp(-dot(g, g));

  float inside = clamp(0.5 - d, 0.0, 1.0);
  float shadow = 0.6 * exp(-max(shape(p - vec2(0.0, 11.0)), 0.0) / 9.0);
  color += glow;
  float alpha = inside + shadow * (1.0 - inside);
  vec3 outColor = color * inside + glow * (1.0 - inside);
  fragColor = vec4(outColor, max(alpha, max(outColor.r, max(outColor.g, outColor.b))));
}
