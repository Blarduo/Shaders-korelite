// gbuffers_terrain.fsh
uniform sampler2D texture;
uniform sampler2D normalMap;
uniform sampler2D heightMap;
varying vec3 viewDirT;
varying vec2 uvCoord;
varying mat3 TBN;
uniform float HEIGHT_SCALE = 0.06;
uniform int POM_LAYERS = 24;
float sampleHeight(vec2 uv) { return texture2D(heightMap, uv).r; }
vec2 ParallaxPOM(vec2 uv, vec3 viewDirT, float heightScale, int minLayers, int maxLayers) {
    float ndotv = clamp(abs(viewDirT.z), 0.0, 1.0);
    float numLayers = mix(float(maxLayers), float(minLayers), ndotv);
    float layerDepth = 1.0 / numLayers;
    vec2 P = viewDirT.xy * heightScale;
    vec2 deltaTex = P / numLayers;
    vec2 currentTex = uv;
    float currentDepth = 0.0;
    float heightFromMap = sampleHeight(currentTex);
    for (int i=0; i<128; i++) {
        if (i >= int(numLayers)) break;
        currentTex -= deltaTex;
        currentDepth += layerDepth;
        heightFromMap = sampleHeight(currentTex);
        if (currentDepth >= heightFromMap) break;
    }
    vec2 prevTex = currentTex + deltaTex;
    float afterDepth = heightFromMap - currentDepth;
    float beforeDepth = sampleHeight(prevTex) - (currentDepth - layerDepth);
    float t = afterDepth / (afterDepth - beforeDepth + 1e-6);
    vec2 finalTex = currentTex + deltaTex * t;
    return finalTex;
}
void main() {
    vec2 uv = uvCoord;
    int minL = max(8, POM_LAYERS/2);
    int maxL = POM_LAYERS;
    vec2 uvPOM = ParallaxPOM(uv, normalize(viewDirT), HEIGHT_SCALE, minL, maxL);
    vec3 albedo = texture2D(texture, uvPOM).rgb;
    vec3 n = texture2D(normalMap, uvPOM).rgb * 2.0 - 1.0;
    vec3 normal = normalize(TBN * n);
    gl_FragData[0] = vec4(albedo, 1.0);
    gl_FragData[1] = vec4(normal * 0.5 + 0.5, 1.0);
}
