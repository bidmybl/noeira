shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float phase;
uniform float amount;
void vertex() {
    float fall = fract(INSTANCE_CUSTOM.r + phase * (0.8 + INSTANCE_CUSTOM.g * 0.4));
    VERTEX.y += (0.5 - fall) * 9.0;
    VERTEX.x += fall * 0.9 - VERTEX.y * 0.1;
}
void fragment() {
    ALBEDO = vec3(0.75,0.82,0.94);
    ALPHA = amount * 0.39 * (1.0 - abs(UV.y * 2.0 - 1.0));
}
