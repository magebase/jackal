shader_type canvas_item;

uniform vec4 tint_color : source_color = vec4(0.05, 0.02, 0.08, 0.82);
uniform float radius : hint_range(0.2, 1.2) = 0.78;
uniform float softness : hint_range(0.01, 1.0) = 0.32;

void fragment() {
    vec2 uv = UV * 2.0 - vec2(1.0);
    float dist = length(uv);
    float vignette = smoothstep(radius - softness, radius + softness, dist);
    COLOR = vec4(tint_color.rgb, tint_color.a * vignette);
}
