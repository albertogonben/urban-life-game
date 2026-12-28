shader_type sky;

uniform float daylight = 1.0;
uniform float twilight = 0.0;
uniform vec4 twilight_color : source_color = vec4(1.0, 0.67, 0.42, 1.0);
uniform vec3 sun_direction = vec3(0.35, 0.8, 0.48);
uniform vec4 day_top : source_color = vec4(0.19, 0.49, 0.81, 1.0);
uniform vec4 day_horizon : source_color = vec4(0.74, 0.87, 0.98, 1.0);
uniform vec4 night_top : source_color = vec4(0.055, 0.09, 0.19, 1.0);
uniform vec4 night_horizon : source_color = vec4(0.18, 0.24, 0.39, 1.0);

float hash_cell(vec2 cell) {
 return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

float noise_at(vec2 point) {
 vec2 cell = floor(point);
 vec2 at = smoothstep(vec2(0.0), vec2(1.0), fract(point));
 return mix(mix(hash_cell(cell), hash_cell(cell + vec2(1, 0)), at.x),
  mix(hash_cell(cell + vec2(0, 1)), hash_cell(cell + vec2(1, 1)), at.x), at.y);
}

void sky() {
 float height = max(EYEDIR.y, 0.0);
 vec3 horizon = mix(night_horizon.rgb, day_horizon.rgb, daylight);
 vec3 top = mix(night_top.rgb, day_top.rgb, daylight);
 float sun_amount = max(dot(EYEDIR, sun_direction), 0.0);
 horizon = mix(horizon, twilight_color.rgb, twilight * (0.55 + 0.40 * pow(sun_amount, 4.0)));
 COLOR = mix(horizon, top, pow(height, 0.74));

 if (!AT_CUBEMAP_PASS && EYEDIR.y > 0.0) {
  vec2 cloud_uv = EYEDIR.xz / (0.32 + height) * 2.3;
  float cloud = noise_at(cloud_uv) * 0.72 + noise_at(cloud_uv * 2.7 + 7.0) * 0.28;
  float veil = smoothstep(0.58, 0.79, cloud) * smoothstep(0.04, 0.25, height);
  vec3 cloud_color = mix(day_horizon.rgb, twilight_color.rgb, twilight * 0.7);
  COLOR = mix(COLOR, cloud_color, veil * (0.12 + 0.57 * daylight) * daylight);
  COLOR += vec3(1.0, 0.83, 0.58) * daylight * smoothstep(0.9997, 0.99986, sun_amount);

  vec2 stars = SKY_COORDS * vec2(300.0, 160.0);
  float seed = hash_cell(floor(stars));
  float star = step(0.983, seed) * (1.0 - smoothstep(0.05, 0.22, length(fract(stars) - 0.5)));
  COLOR += vec3(0.64, 0.75, 1.0) * star * (1.0 - daylight) * smoothstep(0.04, 0.26, height);

  vec3 moon = -sun_direction;
  float disk = smoothstep(0.99958, 0.99974, dot(EYEDIR, moon));
  vec3 shade = normalize(moon * 0.98 + vec3(0.022, 0.016, 0.0));
  float crescent = disk * (1.0 - smoothstep(0.99962, 0.99979, dot(EYEDIR, shade)));
  COLOR = mix(COLOR, vec3(0.73, 0.82, 0.94), crescent * (1.0 - daylight));
 }
}
