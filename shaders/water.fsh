// water.fsh - visual water with reflection/refraction & foam (simplified)
uniform sampler2D sceneTex;
uniform sampler2D normalMap; // water normal detail
uniform sampler2D causticsTex;
uniform sampler2D depthTex;
uniform vec2 iResolution;
uniform float time;
uniform vec3 camPos;

varying vec3 vWorldPos;
varying vec3 vNormal;
varying vec2 vTexCoord;

float fresnel(vec3 viewDir, vec3 normal, float bias, float scale, float power) {
    return bias + scale * pow(1.0 + dot(viewDir, normal), power);
}

vec3 getEnvironmentColor(vec3 dir) {
    // fallback: sample sceneTex at screen center offset by direction
    vec2 uv = vec2(0.5, 0.5) + dir.xz * 0.1;
    return texture2D(sceneTex, uv).rgb;
}

void main() {
    vec3 normal = normalize(vNormal);
    vec3 viewDir = normalize(camPos - vWorldPos);
    float fr = fresnel(viewDir, normal, 0.02, 1.0, 5.0);
    // normal detail
    vec3 nm = texture2D(normalMap, vTexCoord * 4.0 + vec2(time*0.02, time*0.01)).rgb * 2.0 - 1.0;
    normal = normalize(normal + nm * 0.5);
    // reflection
    vec3 refl = reflect(-viewDir, normal);
    vec3 env = getEnvironmentColor(refl);
    // refraction offset
    vec2 refrUV = vTexCoord + normal.xz * 0.02 * (1.0 - fr);
    vec3 refr = texture2D(sceneTex, refrUV).rgb;
    // foam based on depth (approx) and normal slope
    float depth = 0.0;
    #ifdef USE_DEPTH
    depth = texture2D(depthTex, gl_FragCoord.xy / iResolution).r;
    #endif
    float slope = 1.0 - max(0.0, dot(normal, vec3(0.0,1.0,0.0)));
    float foam = smoothstep(0.0, 1.0, slope*5.0) * smoothstep(0.6, 0.0, depth);
    vec3 foamCol = vec3(1.0) * foam;
    // caustics blend
    vec2 causticUV = vWorldPos.xz * 0.05 + vec2(time*0.2, time*0.15);
    vec3 caust = texture2D(causticsTex, fract(causticUV)).rgb * 0.6;
    vec3 col = mix(refr, env, fr);
    col = mix(col, foamCol, foam);
    col += caust * 0.2;
    gl_FragColor = vec4(col, 1.0);
}
