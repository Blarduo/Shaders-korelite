// final.fsh - tone mapping simple
uniform sampler2D colorTex;
uniform float exposure = 1.0;
uniform float gamma = 2.2;
vec3 tonemapACES(vec3 v) {
    v = max(vec3(0.0), v - 0.0);
    return (v*(2.51*v + 0.03)) / (v*(2.43*v + 0.59) + 0.14);
}
void main() {
    vec2 uv = gl_FragCoord.xy / vec2(1920.0,1080.0);
    vec3 col = texture2D(colorTex, uv).rgb;
    col *= exposure;
    col = tonemapACES(col);
    col = pow(col, vec3(1.0 / gamma));
    gl_FragColor = vec4(col, 1.0);
}
