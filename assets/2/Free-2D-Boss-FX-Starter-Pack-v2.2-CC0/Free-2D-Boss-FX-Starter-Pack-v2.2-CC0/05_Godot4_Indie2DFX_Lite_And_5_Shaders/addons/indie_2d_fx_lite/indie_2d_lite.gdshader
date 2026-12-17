shader_type canvas_item;
// Indie 2D FX Lite (CC0 Free) — Crisp Pixel Outline + Hit Flash for Godot 4.x
uniform bool outline_enabled = true;
uniform vec4 outline_color : source_color = vec4(0.08, 0.05, 0.16, 1.0);
uniform float outline_width : hint_range(0.0, 4.0, 0.5) = 1.0;
uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
    vec4 tex = texture(TEXTURE, UV);
    vec4 col = tex;
    if (outline_enabled && tex.a < 0.1 && outline_width > 0.0) {
        vec2 px = TEXTURE_PIXEL_SIZE * outline_width;
        float a = max(
            max(texture(TEXTURE, UV + vec2(px.x, 0.0)).a, texture(TEXTURE, UV - vec2(px.x, 0.0)).a),
            max(texture(TEXTURE, UV + vec2(0.0, px.y)).a, texture(TEXTURE, UV - vec2(0.0, px.y)).a)
        );
        if (a > 0.5) {
            col = outline_color;
        }
    }
    if (col.a > 0.05 && hit_flash > 0.001) {
        col.rgb = mix(col.rgb, flash_color.rgb, hit_flash);
    }
    COLOR = col;
}
