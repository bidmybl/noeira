shader_type spatial;
uniform vec3 tint : source_color;
uniform bool wood;
varying vec3 p;

float grain(vec2 v) {
    vec2 i = floor(v);
    vec2 f = fract(v);
    f = f*f*(3.0-2.0*f);
    vec4 n = fract(sin(dot(i,vec2(23.1,81.7))+vec4(0.0,23.1,81.7,104.8))*2345.0);
    return mix(mix(n.x,n.y,f.x),mix(n.z,n.w,f.x),f.y);
}
void vertex() {
    p = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
}
void fragment() {
    vec2 uv = vec2(p.x+p.y,p.z+p.y);
    float value = grain(uv*380.0);
    if (wood) {
        uv.y += 0.014*sin(uv.x*5.0+uv.y*8.0);
        value = grain(uv*vec2(2.0,145.0))*0.7 + value*0.3;
    }
    ALBEDO = tint * (0.82+value*0.34);
    ROUGHNESS = wood ? 0.60 : 0.91;
}
