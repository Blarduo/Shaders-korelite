// common.glsl - utilidades y FBM
float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}
float noise2(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    float a = hash12(i);
    float b = hash12(i + vec2(1.0, 0.0));
    float c = hash12(i + vec2(0.0, 1.0));
    float d = hash12(i + vec2(1.0, 1.0));
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(a, b, u.x) + (c - a)*u.y*(1.0 - u.x) + (d - b)*u.x*u.y;
}
float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    for (int i=0; i<6; i++) {
        v += a * noise2(p);
        p *= 2.0;
        a *= 0.5;
    }
    return v;
}
float noise3_cheap(vec3 p) {
    float zfloor = floor(p.z);
    float zfrac = fract(p.z);
    float s1 = fbm(p.xy + zfloor * 0.123);
    float s2 = fbm(p.xy + (zfloor+1.0) * 0.123);
    return mix(s1, s2, zfrac);
}
vec3 tonemapACES(vec3 v) {
    v = max(vec3(0.0), v - 0.0);
    return (v*(2.51*v + 0.03)) / (v*(2.43*v + 0.59) + 0.14);
}
uniform float HEIGHT_SCALE = 0.06;
uniform vec2 RESOLUTION = vec2(1920.0,1080.0);
uniform vec2 WIND_DIR = vec2(0.6,0.08);
