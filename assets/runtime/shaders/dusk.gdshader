shader_type sky;
uniform float day;
uniform float dawn;
uniform float dusk;
uniform float wet;
void sky() {
    float h = EYEDIR.y;
    vec3 tint = mix(vec3(0.88,0.59,0.57),vec3(0.38,0.42,0.60),smoothstep(-0.04,0.17,h));
    tint = mix(tint,vec3(0.07,0.11,0.23),smoothstep(0.10,0.55,h));
    vec3 night = mix(vec3(0.14,0.17,0.31),vec3(0.022,0.03,0.09),smoothstep(0.0,0.42,h));
    vec3 light = mix(vec3(0.87,0.89,0.95),vec3(0.24,0.54,0.81),smoothstep(0.0,0.65,h));
    vec3 morning = mix(vec3(1.0,0.74,0.49),vec3(0.42,0.58,0.79),smoothstep(0.0,0.37,h));
    tint = mix(mix(mix(night,light,day),morning,dawn),tint,dusk);
    tint = mix(tint,vec3(dot(tint,vec3(0.22,0.69,0.09)))*vec3(0.61,0.71,0.83),wet*0.8);
    COLOR = mix(tint,vec3(0.18,0.19,0.30),smoothstep(0.0,0.13,-h));
}
