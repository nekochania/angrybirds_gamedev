shader_type canvas_item;
// [02] Zero-Blur Bayer 4x4 Pixel Fire Dissolve (Godot 4.x — zero noise texture needed!)
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float edge_width : hint_range(0.02, 0.30) = 0.14;
uniform vec4 hot_color : source_color = vec4(1.0, 0.94, 0.45, 1.0);
uniform vec4 burn_color : source_color = vec4(1.0, 0.32, 0.08, 1.0);
uniform float vertical_bias : hint_range(-1.0, 1.0) = 0.35;

float bayer4(vec2 p) {
    ivec2 ip = ivec2(mod(floor(p), 4.0));
    int i = ip.y * 4 + ip.x;
    const float m[16] = float[16](
        0.0/16.0, 8.0/16.0, 2.0/16.0, 10.0/16.0,
        12.0/16.0, 4.0/16.0, 14.0/16.0, 6.0/16.0,
        3.0/16.0, 11.0/16.0, 1.0/16.0, 9.0/16.0,
        15.0/16.0, 7.0/16.0, 13.0/16.0, 5.0/16.0
    );
    return m[i];
}
float hash12(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void fragment() {
    vec4 tex = texture(TEXTURE, UV);
    if (tex.a < 0.05) { discard; }
    vec2 px = floor(UV / max(TEXTURE_PIXEL_SIZE, vec2(0.0001)));
    float n = bayer4(px) * 0.45 + hash12(floor(px * 0.5)) * 0.35 + (1.0 - UV.y) * vertical_bias * 0.25;
    float thr = progress * (1.0 + edge_width);
    if (n < thr - edge_width) {
        discard;
    } else if (n < thr) {
        float f = clamp((n - (thr - edge_width)) / edge_width, 0.0, 1.0);
        tex.rgb = mix(burn_color.rgb, hot_color.rgb, f);
    }
    COLOR = tex;
}
