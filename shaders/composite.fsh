// composite.fsh - lluvia + partículas en pantalla + wetness sampling
uniform sampler2D gbuffer0;
uniform sampler2D rainNormal; // shaders/textures/rain_normal.png
uniform sampler2D rainSprites; // shaders/textures/rain_particles.png
uniform sampler2D wetnessTex; // ping-pong wetness (low-res)
uniform vec2 iResolution;
uniform float time;
uniform float wetnessGlobal = 1.0;
uniform vec2 windDir = vec2(0.6, 0.08);

vec3 sampleScene(vec2 uv) { return texture2D(gbuffer0, uv).rgb; }

vec3 ApplyRainRefraction(vec2 uv, float wet) {
    vec2 nrm = texture2D(rainNormal, uv * 0.5).rg * 2.0 - 1.0;
    vec2 offset = nrm * 0.015 * wet + windDir * 0.002 * wet;
    vec3 refr = sampleScene(uv + offset);
    return refr;
}

vec3 DrawRainParticles(vec2 uv, float camDepth) {
    float w = texture2D(wetnessTex, uv).r;
    vec3 col = vec3(0.0);
    if (w > 0.02 && camDepth < 30.0) {
        float seed = fract(uv.x*12.9898 + uv.y*78.233 + time*0.1) * 43758.5453;
        float idx = floor(seed * 16.0);
        float tx = fract(idx / 8.0);
        float ty = floor(idx / 8.0) / 2.0;
        vec2 spriteUV = fract(uv * vec2(1920.0/64.0,1080.0/36.0) + vec2(time*0.6, seed));
        spriteUV = spriteUV * 0.125 + vec2(tx*0.125, ty*0.5);
        vec4 spr = texture2D(rainSprites, spriteUV);
        col = spr.rgb * spr.a;
    }
    return col;
}

void main() {
    vec2 uv = gl_FragCoord.xy / iResolution;
    vec3 scene = sampleScene(uv);
    float camDepth = 10.0;
    float wet = texture2D(wetnessTex, uv).r * wetnessGlobal;
    vec3 refr = ApplyRainRefraction(uv, wet);
    vec3 particles = DrawRainParticles(uv, camDepth);
    vec3 streak = vec3(0.0);
    float steps = 6.0;
    for (float i=1.0; i<=steps; i++) {
        vec2 o = uv + windDir * (i/steps) * 0.02 * wet;
        streak += sampleScene(o);
    }
    streak /= steps;
    float spec = pow(max(dot(normalize(vec3(0.0,0.0,1.0)), vec3(0,0,1)), 0.0), 24.0);
    vec3 finalCol = mix(scene, refr, 0.5 * wet) * (1.0 - 0.25*wet) + streak * 0.12 * wet + particles * 1.2 + spec * wet * vec3(1.0);
    gl_FragColor = vec4(finalCol, 1.0);
}
