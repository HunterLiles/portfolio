// @vertex
#version 300 es

void main() {
  vec2 p = vec2((gl_VertexID << 1) & 2, gl_VertexID & 2);

  gl_Position = vec4(p * 2.0 - 1.0, 0.0, 1.0);
}

// @fragment
#version 300 es
precision highp float;
precision highp int;

uniform float u_time;

out vec4 fragColor;

const uint glyphs[6] = uint[6](0u,        // space
                               0x80u,     // .
                               0x20080u,  // :
                               0x23880u,  // +
                               0xAFABEAu, // #
                               0xE8F4AEu  // @
);

float hash(vec2 p) {
  return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  f = f * f * (3.0 - 2.0 * f);

  return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
             mix(hash(i + vec2(0.0, 1.0)), hash(i + 1.0), f.x), f.y);
}

void main() {
  vec2 cellSize = vec2(8.0, 12.0);
  vec2 cell = floor(gl_FragCoord.xy / cellSize);

  float drift = 0.65 * sin(cell.x * 0.04 - u_time * 0.3);
  vec2 p = vec2((cell.x - u_time * 2.4) / 9.0,
                (cell.y + drift) / 2.5);

  float field = 0.8 * noise(p) + 0.2 * noise(p * 2.1 + vec2(7.0, 3.0));
  float height = smoothstep(0.48, 0.92, field) * 0.78;

  int index = height <= 0.0 ? 0 : min(int(height * 5.0) + 1, 5);

  vec2 local = fract(gl_FragCoord.xy / cellSize);
  vec2 uv = (local - 0.2) / 0.7;

  float ink = 0.0;

  if (all(greaterThanEqual(uv, vec2(0.0))) && all(lessThan(uv, vec2(1.0)))) {
    ivec2 pixel = ivec2(floor(uv * 5.0));
    uint bit = uint(pixel.y * 5 + pixel.x);

    ink = float((glyphs[index] >> bit) & 1u);
  }

  fragColor = vec4(vec3(0.48, 0.5, 0.36) * ink, 1.0);
}
