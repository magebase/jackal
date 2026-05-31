// Based on CC0 2D dissolve with burn edge shader from godotshaders.com.
shader_type canvas_item;

uniform sampler2D dissolve_texture : source_color;
uniform float dissolve_value : hint_range(0.0, 1.0) = 1.0;
uniform float burn_size : hint_range(0.0, 1.0, 0.01) = 0.04;
uniform vec4 burn_color : source_color = vec4(1.0, 0.45, 0.1, 1.0);

void fragment() {
    vec4 main_texture = texture(TEXTURE, UV);
    vec4 noise_texture = texture(dissolve_texture, UV);

    float burn_size_step = burn_size * step(0.001, dissolve_value) * step(dissolve_value, 0.999);
    float threshold = smoothstep(noise_texture.r - burn_size_step, noise_texture.r, dissolve_value);
    float border = smoothstep(noise_texture.r, noise_texture.r + burn_size_step, dissolve_value);

    vec4 out_color = main_texture;
    out_color.a *= threshold;
    out_color.rgb = mix(burn_color.rgb, main_texture.rgb, border);
    COLOR = out_color;
}
