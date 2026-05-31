// Based on CC0 Card Shadow + Pseudo 3D shader from godotshaders.com, adapted for local mouse uniforms.
shader_type canvas_item;

uniform vec4 shadow_color : source_color = vec4(0.02, 0.04, 0.07, 0.45);
uniform vec2 shadow_offset = vec2(10.0, 14.0);
uniform float shadow_blur : hint_range(0.0, 4.0) = 1.2;
uniform float hover_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec2 pointer_uv = vec2(0.5, 0.5);
uniform float tilt_strength : hint_range(0.0, 0.4) = 0.16;
uniform float wobble_amount : hint_range(0.0, 0.2) = 0.02;

vec4 sample_safe(sampler2D tex, vec2 uv) {
    if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
        return vec4(0.0);
    }
    return texture(tex, uv);
}

vec4 blur_shadow(sampler2D tex, vec2 uv, vec2 pixel_size) {
    if (shadow_blur <= 0.01) {
        return sample_safe(tex, uv);
    }

    vec2 px = pixel_size;
    vec4 accum = vec4(0.0);
    float weight_total = 0.0;
    int kernel = int(clamp(shadow_blur * 2.0, 1.0, 6.0));

    for (int x = -6; x <= 6; x++) {
        if (abs(x) > kernel) {
            continue;
        }
        for (int y = -6; y <= 6; y++) {
            if (abs(y) > kernel) {
                continue;
            }
            vec2 o = vec2(float(x), float(y)) * px;
            float dist2 = float(x * x + y * y);
            float w = exp(-dist2 / max(0.0001, shadow_blur * 6.0));
            accum += sample_safe(tex, uv + o) * w;
            weight_total += w;
        }
    }

    return weight_total > 0.0 ? (accum / weight_total) : vec4(0.0);
}

void fragment() {
    vec2 centered = UV - vec2(0.5);
    vec2 pointer = (pointer_uv - vec2(0.5)) * 2.0;

    float tilt_x = pointer.x * tilt_strength * hover_amount;
    float tilt_y = pointer.y * tilt_strength * hover_amount;
    float wobble = sin(TIME * 8.0 + UV.x * 16.0 + UV.y * 12.0) * wobble_amount * hover_amount;

    vec2 pseudo_uv = UV;
    pseudo_uv.x += centered.y * tilt_x + wobble;
    pseudo_uv.y += -centered.x * tilt_y;

    vec2 sh_uv = pseudo_uv + shadow_offset * TEXTURE_PIXEL_SIZE;
    vec4 main_tex = sample_safe(TEXTURE, pseudo_uv);
    vec4 sh_tex = blur_shadow(TEXTURE, sh_uv, TEXTURE_PIXEL_SIZE);
    vec4 shadow = vec4(shadow_color.rgb, sh_tex.a * shadow_color.a);

    COLOR = mix(shadow, main_tex, main_tex.a);
}
