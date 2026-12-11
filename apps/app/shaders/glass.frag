#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec4 uPill;
uniform vec4 uChip;
uniform float uSmooth;
uniform float uFill;
uniform float uShine;
uniform float uGlow;

out vec4 fragColor;

float capsule(vec2 p, vec4 s) {
  vec2 q = abs(p - s.xy) - s.zw + s.w;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - s.w;
}

float shape(vec2 p) {
  float a = capsule(p, uPill);
  float b = capsule(p, uChip);
  float h = clamp(0.5 + 0.5 * (b - a) / uSmooth, 0.0, 1.0);
  return mix(b, a, h) - uSmooth * h * (1.0 - h);
}

void main() {
  vec2 p = FlutterFragCoord().xy;
  float d = shape(p);

  vec2 e = vec2(0.8, 0.0);
  vec2 n = vec2(shape(p + e.xy) - shape(p - e.xy), shape(p + e.yx) - shape(p - e.yx));
  n = length(n) > 0.0001 ? normalize(n) : vec2(0.0, -1.0);

  float chip = clamp(0.5 + 0.5 * (capsule(p, uPill) - capsule(p, uChip)) / 20.0, 0.0, 1.0);
  vec4 own = chip > 0.5 ? uChip : uPill;
  float v = clamp((p.y - own.y + own.w) / (2.0 * own.w), 0.0, 1.0);

  vec3 pillColor = mix(vec3(0.095, 0.098, 0.118), vec3(0.050, 0.053, 0.064), v);
  vec3 chipColor = mix(vec3(0.158, 0.162, 0.185), vec3(0.112, 0.116, 0.138), v);
  float u = clamp((p.x - uPill.x + uPill.z) / (2.0 * uPill.z), 0.0, 1.0);
  vec3 blue = mix(vec3(0.290, 0.300, 0.700), vec3(0.212, 0.200, 0.615), u);
  blue += 0.045 * (1.0 - v);

  float edge = mix(uPill.x + uPill.z + 30.0, uPill.x - uPill.z - 30.0, uFill);
  float filled = smoothstep(edge - 16.0, edge + 16.0, p.x) * step(0.0001, uFill);
  vec3 color = mix(mix(pillColor, blue, filled), chipColor, chip);

  float top = clamp(-n.y, 0.0, 1.0);
  float bottom = clamp(n.y, 0.0, 1.0);
  float rim = 1.0 - smoothstep(0.4, 2.2, -d);
  vec3 rimColor = mix(vec3(0.150, 0.156, 0.185), vec3(0.370, 0.385, 0.450), top);
  rimColor = mix(rimColor, vec3(0.260, 0.270, 0.330), bottom * 0.6);
  rimColor = mix(rimColor, vec3(0.450, 0.470, 0.850), filled * (1.0 - chip) * 0.75);
  color = mix(color, rimColor, rim);
  color += 0.035 * top * (1.0 - smoothstep(0.0, 14.0, -d));

  float x = mix(uChip.x - uChip.z, uChip.x + uChip.z, uShine);
  float streak = (p.x - x - (p.y - uChip.y) * 0.4) / 8.0;
  color += 0.42 * sin(3.14159 * uShine) * exp(-streak * streak) * chip;

  vec2 neck = vec2(uPill.x, (uChip.y + uChip.w + uPill.y - uPill.w) * 0.5);
  vec2 g = (p - neck) / vec2(20.0, 12.0);
  vec3 glow = vec3(0.34, 0.36, 0.72) * 0.55 * uGlow * exp(-dot(g, g));

  float inside = clamp(0.5 - d, 0.0, 1.0);
  float shadow = 0.6 * exp(-max(shape(p - vec2(0.0, 11.0)), 0.0) / 9.0);
  color += glow;
  float alpha = inside + shadow * (1.0 - inside);
  vec3 outColor = color * inside + glow * (1.0 - inside);
  fragColor = vec4(outColor, max(alpha, max(outColor.r, max(outColor.g, outColor.b))));
}
