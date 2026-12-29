shader_type spatial;
render_mode unshaded;

// A small original sunset print for the monitor face.
void fragment() {
    vec2 p = vec2(UV.x * 1.85, 1.0 - UV.y);
    vec3 color = mix(vec3(0.90,0.51,0.38),vec3(0.15,0.15,0.32),p.y);
    color += vec3(0.45,0.39,0.26) * (1.0-smoothstep(0.105,0.11,length(p-vec2(1.25,0.55))));
    for(int i = 0; i < 4; i++) {
        float layer = float(i);
        float x = p.x + layer*2.7;
        float ridge = 0.46 - 0.093*layer + sin(x*4.2)*0.12 + sin(x*13.0)*0.026 + sin(x*33.0)*0.012;
        color = mix(color, vec3(0.33,0.27,0.4) - vec3(0.085,0.065,0.08)*layer,1.0-smoothstep(ridge,ridge+0.006,p.y));
    }
    ALBEDO = color;
}
