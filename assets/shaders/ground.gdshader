// Ground of the hill: grass on top, layered dirt on the cut side facing the camera.
shader_type spatial;

uniform vec3 grass_color : source_color = vec3(0.36, 0.72, 0.28);
uniform vec3 grass_dark : source_color = vec3(0.24, 0.55, 0.2);
uniform vec3 dirt_color : source_color = vec3(0.55, 0.37, 0.22);
uniform vec3 dirt_dark : source_color = vec3(0.38, 0.24, 0.14);
uniform float grass_band = 0.45;

varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float stripes(float y, float x) {
	float wave = sin(x * 0.21) * 0.35 + sin(x * 0.067) * 0.8;
	return smoothstep(0.35, 0.65, fract((y + wave) * 0.55));
}

void fragment() {
	float speckle = hash(floor(world_pos.xz * 6.0) + floor(world_pos.y * 6.0));
	vec3 grass = mix(grass_color, grass_dark, speckle * 0.35 + stripes(world_pos.z * 3.0, world_pos.x) * 0.15);
	vec3 color;
	float roughness_value = 0.95;
	if (world_normal.y > 0.35) {
		color = grass;
	} else {
		vec3 dirt = mix(dirt_color, dirt_dark, stripes(world_pos.y, world_pos.x) * 0.6 + speckle * 0.2);
		color = dirt;
	}
	ALBEDO = color;
	ROUGHNESS = roughness_value;
}
