shader_type canvas_item;
// [04] Ice Freeze Crystal Tint + Posterized Stone Petrify Toggle (Godot 4.x)
uniform float freeze_amount : hint_range(0.0, 1.0) = 0.85;
uniform float petrify_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 ice_deep : source_color = vec4(0.12, 0.48, 0.88, 1.0);
uniform vec4 ice_bright : source_color = vec4(0.84, 0.98, 1.0, 1.0);
uniform float frost_shimmer : hint_range(0.0, 1.0) = 0.25;

void fragment() {
    vec4 tex = texture(TEXTURE, UV);
    if (tex.a < 0.05) { COLOR = tex; } else {
        float lum = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
        float diag = smoothstep(0.65, 0.98, sin((UV.x + UV.y) * 14.0 - TIME * 2.5));
        vec3 ice = mix(ice_deep.rgb, ice_bright.rgb, clamp(lum * 1.25 + diag * frost_shimmer, 0.0, 1.0));
        vec3 col = mix(tex.rgb, ice, freeze_amount);
        float q = floor(lum * 4.0 + 0.5) / 4.0;
        vec3 stone = vec3(q * 0.82, q * 0.84, q * 0.88);
        col = mix(col, stone, petrify_amount);
        COLOR = vec4(col, tex.a);
    }
}
