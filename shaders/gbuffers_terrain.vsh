// gbuffers_terrain.vsh
varying vec3 viewDirT;
varying vec3 worldPos;
varying vec2 uvCoord;
varying mat3 TBN;
void main() {
    vec4 pos = gl_ModelViewMatrix * gl_Vertex;
    worldPos = gl_Vertex.xyz;
    uvCoord = gl_MultiTexCoord0.xy;
    vec3 N = normalize(gl_NormalMatrix * gl_Normal);
    vec3 T = normalize(vec3(gl_ModelViewMatrix * vec4(1.0,0.0,0.0,0.0)).xyz);
    vec3 B = cross(N, T);
    TBN = mat3(T, B, N);
    vec3 viewWorld = normalize((gl_ModelViewMatrix * vec4(0.0,0.0,0.0,1.0)).xyz - worldPos);
    viewDirT = TBN * viewWorld;
    gl_Position = gl_ProjectionMatrix * pos;
}
