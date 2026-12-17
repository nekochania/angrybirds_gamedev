shader_type canvas_item;
// [05] Chromatic RGB Split + Horizontal Scanline Glitch Tear (Godot 4.x)
uniform float intensity : hint_range(0.0, 1.0) = 0.65;
uniform float speed : hint_range(1.0, 40.0) = 18.0;
uniform float slice_count : hint_range(6.0, 64.0) = 24.0;

float hash12(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void fragment() {
    float row = floor(UV.y * slice_count);
    float tick = floor(TIME * speed);
    float rnd = hash12(vec2(row, tick));
    vec2 uv = UV;
    if (rnd > 1.0 - intensity * 0.45) {
        uv.x += (rnd - 0.5) * 0.09 * intensity;
    }
    vec4 base = texture(TEXTURE, uv);
    float shift = TEXTURE_PIXEL_SIZE.x * 3.0 * intensity;
    float r = texture(TEXTURE, uv + vec2(shift, 0.0)).r;
    float b = texture(TEXTURE, uv - vec2(shift, 0.0)).b;
    vec3 col = mix(base.rgb, vec3(r, base.g, b), intensity * 0.85);
    COLOR = vec4(col, base.a);
}
