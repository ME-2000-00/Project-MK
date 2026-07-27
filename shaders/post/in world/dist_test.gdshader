shader_type spatial;
render_mode unshaded;

uniform sampler2D SCREEN_TEXTURE: hint_screen_texture, filter_linear_mipmap;
uniform sampler2D DEPTH_TEXTURE : source_color, hint_depth_texture;


uniform float contrast : hint_range(0,5) = 2.0;      // increase for more punch
uniform float saturation : hint_range(0,5) = 2.0;    // increase for neon colors
uniform float posterize_levels : hint_range(1,16) = 4.0; // 1 = black/white, 16 = subtle

uniform float depth_range:hint_range(0.1, 100.0, 0.1);

void vertex(){
	POSITION = vec4(VERTEX, 1.0);
}

void fragment() {
    // grab the current screen pixel
    vec4 col = texture(SCREEN_TEXTURE, SCREEN_UV);

    // --- Contrast Boost ---
    col.rgb = (col.rgb - 0.5) * contrast + 0.5;

    // --- Saturation Boost ---
    float intensity = dot(col.rgb, vec3(0.299, 0.587, 0.114)); // grayscale
    col.rgb = mix(vec3(intensity), col.rgb, saturation);

    // --- Posterization ---
    if (posterize_levels > 1.0) {
        col.rgb = floor(col.rgb * posterize_levels) / posterize_levels;
    }

    //ALBEDO = col.rgb;
    ALBEDO = col.rgb;
}
