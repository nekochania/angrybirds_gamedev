shader_type canvas_item;
// [03] Balatro-Style Iridescent Holographic Foil Sheen (Godot 4.x)
uniform float strength : hint_range(0.0, 1.0) = 0.65;
uniform float speed : hint_range(0.0, 6.0) = 1.8;
uniform float stripe_density : hint_range(1.0, 12.0) = 5.0;
uniform float sparkle_boost : hint_range(0.0, 1.0) = 0.35;

void fragment() {
    vec4 tex = texture(TEXTURE, UV);
    if (tex.a < 0.05) { COLOR = tex; } else {
        float phase = (UV.x * stripe_density + UV.y * (stripe_density * 0.72)) - TIME * speed;
        vec3 foil = 0.55 + 0.45 * cos(phase + vec3(0.0, 2.094, 4.188));
        float sheen = pow(max(0.0, sin(phase * 1.5)), 4.0) * sparkle_boost;
        float scan = 0.88 + 0.12 * sin(UV.y * 140.0 + TIME * 5.0);
        vec3 out_rgb = mix(tex.rgb, tex.rgb * 0.65 + foil * 0.62 * scan + vec3(sheen), strength);
        COLOR = vec4(out_rgb, tex.a);
    }
}
