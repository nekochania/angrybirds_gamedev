shader_type canvas_item;
// [01] Pixel-Perfect Outline (4/8-Way) + Hit Flash + Boss Rage Pulse (Godot 4.x)
uniform vec4 outline_color : source_color = vec4(0.08, 0.05, 0.16, 1.0);
uniform float outline_width : hint_range(0.0, 4.0, 0.5) = 1.0;
uniform bool eight_way = true;
uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float rage_glow : hint_range(0.0, 1.0) = 0.0;
uniform vec4 rage_color : source_color = vec4(1.0, 0.85, 0.25, 1.0);

void fragment() {
    vec4 tex = texture(TEXTURE, UV);
    vec2 px = TEXTURE_PIXEL_SIZE * outline_width;
    float a = tex.a;
    a = max(a, texture(TEXTURE, UV + vec2(px.x, 0.0)).a);
    a = max(a, texture(TEXTURE, UV - vec2(px.x, 0.0)).a);
    a = max(a, texture(TEXTURE, UV + vec2(0.0, px.y)).a);
    a = max(a, texture(TEXTURE, UV - vec2(0.0, px.y)).a);
    if (eight_way) {
        a = max(a, texture(TEXTURE, UV + vec2(px.x, px.y)).a);
        a = max(a, texture(TEXTURE, UV + vec2(-px.x, px.y)).a);
        a = max(a, texture(TEXTURE, UV + vec2(px.x, -px.y)).a);
        a = max(a, texture(TEXTURE, UV + vec2(-px.x, -px.y)).a);
    }
    vec4 col = tex;
    if (tex.a < 0.1 && a > 0.5) {
        col = outline_color;
    } else if (tex.a >= 0.1) {
        float pulse = 0.5 + 0.5 * sin(TIME * 10.0);
        col.rgb = mix(col.rgb, rage_color.rgb, rage_glow * 0.38 * pulse);
        col.rgb = mix(col.rgb, flash_color.rgb, hit_flash);
    }
    COLOR = col;
}
