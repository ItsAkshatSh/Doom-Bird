shader_type canvas_item;

uniform float aspect : hint_range(0.1, 4.0) = 0.923;
uniform float density : hint_range(0.0, 1.0) = 0.55;
uniform vec4 snow_color : source_color = vec4(1.0, 1.0, 1.0, 0.9);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float snow_layer(vec2 uv, float scale, float speed, float seed) {
	vec2 p = uv * scale;
	p.y -= TIME * speed;
	p.x += sin(TIME * 0.7 + p.y * 0.35 + seed) * 0.35 + TIME * 0.03 * scale;
	vec2 cell = floor(p);
	vec2 f = fract(p) - 0.5;
	float rnd = hash(cell + seed);
	vec2 offset = vec2(hash(cell + seed + 1.3), hash(cell + seed + 2.7)) - 0.5;
	float d = length(f - offset * 0.6);
	float size = mix(0.05, 0.14, hash(cell + seed + 4.1));
	float flake = 1.0 - smoothstep(0.0, size, d);
	return flake * step(1.0 - density, rnd);
}

void fragment() {
	vec2 uv = vec2(UV.x * aspect, UV.y);
	float s = snow_layer(uv, 14.0, 0.35, 0.0) * 0.9;
	s += snow_layer(uv, 22.0, 0.55, 10.0) * 0.7;
	s += snow_layer(uv, 34.0, 0.85, 20.0) * 0.5;
	COLOR = vec4(snow_color.rgb, clamp(s, 0.0, 1.0) * snow_color.a);
}
