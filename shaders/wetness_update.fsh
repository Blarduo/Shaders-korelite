// wetness_update.fsh - produce la próxima wetness textura (ping-pong)
uniform sampler2D prevWetness;
uniform sampler2D rainMask;
uniform vec2 iResolution;
uniform float time;
uniform float decayPerSecond = 0.25;
uniform float rainStrength = 1.0;
void main() {
    vec2 uv = gl_FragCoord.xy / iResolution;
    float prev = texture2D(prevWetness, uv).r;
    float rain = texture2D(rainMask, uv).r * rainStrength;
    float dt = 1.0/60.0;
    float decayed = prev * max(0.0, 1.0 - decayPerSecond * dt);
    float added = rain * 0.9;
    float nextW = clamp(decayed + added, 0.0, 1.0);
    gl_FragColor = vec4(nextW, nextW, nextW, 1.0);
}
