// Based on MIT-licensed "2D Liquid Wave" by PWira (godotshaders.com), adapted for circular orb masking.
shader_type canvas_item;

uniform float liquid_level : hint_range(0.0, 1.0) = 0.5;
uniform vec4 liquid_color : source_color = vec4(0.2, 0.5, 1.0, 0.85);
uniform vec4 foam_color : source_color = vec4(0.85, 0.92, 1.0, 0.65);
uniform vec4 glass_color : source_color = vec4(0.12, 0.15, 0.22, 0.32);
uniform vec4 border_color : source_color = vec4(0.95, 0.97, 1.0, 0.9);
uniform float border_width : hint_range(0.001, 0.08) = 0.016;
uniform float wave_amplitude : hint_range(0.0, 0.1) = 0.02;
uniform float wave_frequency : hint_range(0.0, 20.0) = 8.0;
uniform float wave_speed : hint_range(0.0, 5.0) = 2.0;
uniform float gravity_angle : hint_range(-3.14159, 3.14159) = 0.0;
uniform float foam_thickness : hint_range(0.0, 0.1) = 0.018;
uniform float shine_intensity : hint_range(0.0, 1.0) = 0.25;
uniform bool add_bubble = true;
uniform float bubble_scale : hint_range(1.0, 60.0) = 14.0;
uniform float bubble_speed : hint_range(0.0, 2.0) = 0.45;
uniform float bubble_threshold : hint_range(0.7, 0.99) = 0.92;
uniform float orb_radius : hint_range(0.2, 0.5) = 0.48;

float random(vec2 st) {
    return fract(sin(dot(st.xy, vec2(12.9898, 78.233))) * 43758.5453123);
}

float noise(vec2 st) {
    vec2 i = floor(st);
    vec2 f = fract(st);

    float a = random(i);
    float b = random(i + vec2(1.0, 0.0));
    float c = random(i + vec2(0.0, 1.0));
    float d = random(i + vec2(1.0, 1.0));

    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(a, b, u.x) + (c - a) * u.y * (1.0 - u.x) + (d - b) * u.x * u.y;
}

vec2 rotate_uv(vec2 uv, float angle) {
    float c = cos(angle);
    float s = sin(angle);
    return vec2(uv.x * c - uv.y * s, uv.x * s + uv.y * c);
}

void fragment() {
    vec2 uv = UV;
    vec2 centered = uv - vec2(0.5);
    float dist = length(centered);

    vec4 final_color = vec4(0.0);
    if (dist <= orb_radius) {
        vec2 rotated = rotate_uv(centered, -gravity_angle) + vec2(0.5);
        float wave = sin(rotated.x * wave_frequency + TIME * wave_speed) * wave_amplitude;
        float surface_y = (1.0 - liquid_level) + wave;

        vec4 out_color = glass_color;

        if (rotated.y > surface_y) {
            vec4 base = liquid_color;
            float internal_wave = noise(vec2(rotated.x * 3.0, rotated.y * 3.0 + TIME * 0.5)) * 0.1;
            base.rgb += vec3(internal_wave);

            if (add_bubble) {
                vec2 bubble_uv = rotated * bubble_scale;
                bubble_uv.y += TIME * bubble_speed;
                float bubble_noise = noise(bubble_uv);
                float bubbles = step(bubble_threshold, bubble_noise);
                base.rgb += vec3(bubbles * 0.3);
            }

            float shine = pow(1.0 - abs(uv.x - 0.5) * 2.0, 3.0) * shine_intensity;
            base.rgb += vec3(shine);

            float depth_factor = 1.0 - (rotated.y - surface_y) / max(0.0001, 1.0 - surface_y);
            base.rgb *= 0.7 + depth_factor * 0.3;
            out_color = base;
        } else if (rotated.y > surface_y - foam_thickness) {
            float foam_factor = (surface_y - rotated.y) / max(foam_thickness, 0.0001);
            float foam_noise = noise(vec2(rotated.x * 20.0, TIME * 2.0));
            foam_factor *= foam_noise;
            out_color = mix(liquid_color, foam_color, foam_factor);
        }

        float rim = smoothstep(orb_radius, orb_radius - border_width, dist);
        vec4 with_border = mix(out_color, border_color, rim);

        float glare = smoothstep(0.38, 0.0, length(uv - vec2(0.32, 0.26))) * 0.18;
        with_border.rgb += vec3(glare);
        final_color = with_border;
    }

    COLOR = final_color;
}
