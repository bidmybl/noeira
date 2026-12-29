shader_type sky;
void sky() {
    float h = EYEDIR.y;
    vec3 tint = mix(vec3(0.88,0.59,0.57),vec3(0.38,0.42,0.60),smoothstep(-0.04,0.17,h));
    tint = mix(tint,vec3(0.07,0.11,0.23),smoothstep(0.10,0.55,h));
    COLOR = mix(tint,vec3(0.18,0.19,0.30),smoothstep(0.0,0.13,-h));
}
