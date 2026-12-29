shader_type spatial;
render_mode unshaded;
uniform float day;
uniform float reaction;
uniform float twilight;
uniform float wet;
varying vec3 world;
varying vec3 face;
varying float seed;

float hash(vec2 p) {
    vec3 q = fract(p.xyx * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}
void vertex() {
    world = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
    face = NORMAL;
    seed = INSTANCE_CUSTOM.r;
}
void fragment() {
    float depth = smoothstep(52.0,310.0,-world.z);
    vec3 base = vec3(0.085,0.11,0.18) * (0.8 + seed + abs(face.x)*0.45);
    vec2 grid = vec2((world.x+world.z)/(1.65+seed),world.y/3.15);
    vec2 cell = floor(grid);
    vec2 uv = abs(fract(grid)-0.5);
    float r = hash(cell+seed*79.0);
    float lit = step(0.73+seed*0.14,r);
    vec2 mask = 1.0-smoothstep(vec2(0.19,0.18),vec2(0.29,0.29),uv);
    vec3 lamp = mix(vec3(1.0,0.68,0.40),vec3(0.65,0.81,1.0),step(0.96,r));
    base += mask.x*mask.y*(1.0-abs(face.y))*mix(vec3(0.04,0.06,0.09),lamp*(0.92-0.8*day)*(1.0+reaction),lit);
    float fog = clamp(depth*0.86 + smoothstep(0.0,65.0,-world.y)*0.24,0.0,0.93);
    vec3 haze = mix(vec3(0.12,0.16,0.28),vec3(0.69,0.78,0.86),day);
    haze = mix(haze,vec3(0.59,0.52,0.63),twilight);
    ALBEDO = mix(base*(0.83+day*0.9+0.17*twilight),haze,min(0.96,fog+wet*0.23));
}
