shader_type spatial;

uniform sampler2D wind_noise: filter_nearest;
uniform float UVscale = 0.3;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec2 offset1 = vec2(TIME * 0.05,TIME * -0.2);
	vec2 offset2 = vec2(TIME * -0.05,TIME * -0.2);

	vec3 col1 = texture(wind_noise, (UV * UVscale - 1.0) + offset1).rgb;
	vec3 col2 = texture(wind_noise, UV * UVscale + offset2).rgb;

	ALBEDO = vec3(
		(col1.r + col2.r) / 2.0,
		(col1.g + col2.g) / 2.0,
		(col1.b + col2.b) / 2.0
	);
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
