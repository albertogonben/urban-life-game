shader_type spatial;
render_mode cull_disabled;

uniform vec4 glass : source_color = vec4(0.255, 0.333, 0.408, 1.0);
uniform float light_level = 0.0;
uniform float interval_seed = 0.0;
varying vec2 pane_point;
varying flat vec2 building;

void vertex() {
 pane_point = VERTEX.xy;
 building = round(MODEL_MATRIX[3].xz * 2.0);
}

void fragment() {
 // The existing Brisa panes are centered in three columns and three rows.
 vec2 pane = floor(vec2((pane_point.x + 4.5) / 3.0, pane_point.y / 3.0));
 float seed = fract(sin(dot(pane, vec2(79.4, 17.3)) + dot(building, vec2(4.5, 6.7))
  + interval_seed * 0.71) * 4375.853);
 ALBEDO = glass.rgb;
 ROUGHNESS = 0.74;
 EMISSION = vec3(1.0, 0.65, 0.27) * light_level * step(0.66, seed) * mix(0.38, 0.70, seed);
}
