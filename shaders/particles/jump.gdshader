shader_type spatial;

uniform sampler2D air_tex;



void vertex() {
	// Called for every vertex the material is visible on.
}


void fragment() {
	vec3 col = vec3(0,0,0);
	
	
	if (texture(air_tex, UV).rgb == vec3(0,0,0)) {
		ALPHA = 0;
	}
	col = texture(air_tex, UV).rgb;
	
	ALBEDO = col;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
