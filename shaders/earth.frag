#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uRotation;   // radyan, y ekseni; count'a bağlı
uniform float uGlow;       // 0..1, completion swell; normalde 0
uniform sampler2D uEarth;  // equirectangular harita

out vec4 fragColor;
const float PI = 3.14159265359;

mat3 rotY(float a) {
  float c = cos(a), s = sin(a);
  return mat3(c, 0., s, 0., 1., 0., -s, 0., c);
}

void main() {
  vec2 p2 = (FlutterFragCoord().xy / uSize) * 2.0 - 1.0;
  float r2 = dot(p2, p2);
  if (r2 > 1.0) { fragColor = vec4(0.0); return; }

  float z = sqrt(1.0 - r2);
  vec3 normal = vec3(p2.x, p2.y, z);
  vec3 sp = rotY(uRotation) * normal;

  float u = 0.5 + atan(sp.z, sp.x) / (2.0 * PI);
  float v = 0.5 - asin(clamp(sp.y, -1.0, 1.0)) / PI;
  vec3 albedo = texture(uEarth, vec2(u, v)).rgb;

  // sakin / koyu aydınlatma
  vec3 lightDir = normalize(vec3(-0.4, 0.55, 0.75));
  float diff = clamp(dot(normal, lightDir), 0.0, 1.0);
  vec3 color = albedo * (0.22 + diff * 0.65);

  // merkezde hafif karartma: sayının okunabilirliği
  float vign = mix(0.55, 1.0, smoothstep(0.0, 0.75, length(p2)));
  color *= vign;

  // atmosfer + completion swell (flash değil)
  float rim = pow(1.0 - z, 2.5);
  float rimStrength = 0.6 + uGlow * 1.1;
  color += vec3(0.16, 0.78, 0.72) * rim * rimStrength;

  fragColor = vec4(color, 1.0);
}
