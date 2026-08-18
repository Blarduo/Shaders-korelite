// water.vsh - Gerstner displacement for water surface
attribute vec4 position;
attribute vec3 normal;
attribute vec2 texcoord0;
varying vec3 vWorldPos;
varying vec3 vNormal;
varying vec2 vTexCoord;
uniform mat4 projectionMatrix;
uniform mat4 modelViewMatrix;
uniform float time;

// simple gerstner utility
vec3 gerstnerWave(vec3 pos, float A, float L, float S, vec2 dir) {
    float k = 2.0 * 3.14159265 / L;
    float phase = k * dot(dir, pos.xz) + time * S;
    float Q = 0.6;
    float cosP = cos(phase);
    float sinP = sin(phase);
    vec3 D = vec3(dir.x * (Q * A * cosP), A * sinP, dir.y * (Q * A * cosP));
    return D;
}

void main() {
    vec3 pos = position.xyz;
    // combine several gerstner waves
    vec3 disp = vec3(0.0);
    disp += gerstnerWave(pos, 0.6, 12.0, 0.8, normalize(vec2(1.0, 0.2)));
    disp += gerstnerWave(pos, 0.3, 6.0, 1.2, normalize(vec2(0.7, 0.9)));
    disp += gerstnerWave(pos, 0.15, 3.0, 1.8, normalize(vec2(-0.6, 0.4)));
    vec4 worldPos = modelViewMatrix * vec4(pos + disp, 1.0);
    vWorldPos = worldPos.xyz;
    vTexCoord = texcoord0;
    // approximate normal (could be improved in frag shader)
    vNormal = normal;
    gl_Position = projectionMatrix * worldPos;
}
