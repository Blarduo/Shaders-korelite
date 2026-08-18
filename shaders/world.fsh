// world.fsh - volumetric clouds (mejorada)
uniform vec3 camPos;
uniform mat4 invProjView;
uniform sampler2D sceneTex;
uniform sampler2D cloudNoise; // shaders/textures/cloud_noise.png
uniform vec2 iResolution;
uniform float time;
uniform float cloudLayerHeight = 150.0;
uniform float cloudScale = 1.0;
uniform int cloudSteps = 32;
uniform float cloudCoverage = 0.6;
uniform vec2 windDir = vec2(0.6, 0.08);

float sampleCloudNoise(vec3 p) {
    const float SLICE = 256.0;
    const int TW = 8;
    const int TH = 4;
    float zidx = mod(floor(p.z), 32.0);
    float sx = mod(zidx, float(TW));
    float sy = floor(zidx / float(TW));
    vec2 tileUV = fract(p.xy * 0.02);
    float TWf = SLICE * float(TW);
    float THf = SLICE * float(TH);
    vec2 uv = vec2((tileUV.x * SLICE + sx*SLICE) / TWf, (tileUV.y * SLICE + sy*SLICE) / THf);
    return texture2D(cloudNoise, uv).r;
}

float lightOcclusion(vec3 pos, vec3 sunDir) {
    float occ = 0.0;
    for (int i=0; i<8; i++) {
        vec3 sp = pos + sunDir * (float(i) * 10.0);
        float den = sampleCloudNoise(sp * (0.001 * cloudScale));
        occ += den * 0.12;
        if (occ > 1.0) return 1.0;
    }
    return clamp(occ, 0.0, 1.0);
}

vec3 RayDirection(vec2 fragCoord) {
    vec2 ndc = (fragCoord / iResolution) * 2.0 - 1.0;
    vec4 eye = invProjView * vec4(ndc, 1.0, 1.0);
    eye /= eye.w;
    return normalize(eye.xyz - camPos);
}

void main() {
    vec2 frag = gl_FragCoord.xy;
    vec3 rayDir = RayDirection(frag);
    float t = 0.0;
    float tMax = 2000.0;
    float stepSize = tMax / float(max(1, cloudSteps));
    vec3 accumColor = vec3(0.0);
    float accumAlpha = 0.0;
    vec3 sunDir = normalize(vec3(0.3, 0.7, 0.2));
    for (int i=0; i<128; i++) {
        if (i >= cloudSteps) break;
        vec3 pos = camPos + rayDir * (t + float(i) * stepSize);
        float h = pos.y - cloudLayerHeight;
        if (h > -120.0 && h < 200.0) {
            vec3 npos = pos * (0.001 * cloudScale) + vec3(time * 0.01 * windDir.x, time * 0.01 * windDir.y, 0.0);
            float zcoord = fract(pos.z * 0.01) * 32.0;
            float den = sampleCloudNoise(vec3(npos.x, npos.y, zcoord));
            den = smoothstep(0.4, 0.85, den) * cloudCoverage;
            float detail = noise3_cheap(npos * 16.0) * 0.45;
            den += detail * 0.35;
            den = clamp(den, 0.0, 1.0);
            float alpha = den * 0.06;
            float occ = lightOcclusion(pos * (0.001 * cloudScale), sunDir);
            vec3 light = vec3(1.0, 0.98, 0.95) * (1.0 - occ * 0.9);
            vec3 col = mix(vec3(0.78,0.80,0.84), light, den);
            col += vec3(0.05,0.06,0.08) * pow(den, 2.0);
            accumColor += (1.0 - accumAlpha) * col * alpha;
            accumAlpha += (1.0 - accumAlpha) * alpha;
            if (accumAlpha > 0.985) break;
        }
    }
    vec3 scene = texture2D(sceneTex, frag / iResolution).rgb;
    vec3 outCol = mix(scene, accumColor + scene * 0.03, accumAlpha);
    gl_FragColor = vec4(outCol, 1.0);
}
