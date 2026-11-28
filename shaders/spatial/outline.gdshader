shader_type spatial;
render_mode unshaded;

uniform float thickness: hint_range(0.0, 1.0, 0.01) = 0.1;
uniform vec3 line_color: source_color = vec3(0.0);

uniform sampler2D DEPTH_TEXTURE: source_color, hint_depth_texture;

void vertex() {
	
}

void fragment() {
	bool outline = true;
	float check_times = 0.0;
	
	
	
	
	if (outline) {
		discard;
	}
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
