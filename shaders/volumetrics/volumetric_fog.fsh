#version 330 core
in vec2 v_TexCoord;
out vec4 FragColor;

uniform sampler2D uDepth;
uniform sampler2D uFogHistory;
uniform vec3 uFogColor;
uniform vec3 uCamPos;
uniform vec3 uLightDir;
uniform float uFogDensity;
uniform float uAnisotropy;
uniform float uTime;
uniform mat4 uInvProjection;

vec3 reconstructViewPos(vec2 uv, float depth) {
    float z = depth * 2.0 - 1.0;
    vec4 clip = vec4(uv*2.0-1.0, z, 1.0);
    vec4 view = uInvProjection * clip;
    view /= view.w;
    return view.xyz;
}

float phaseHG(float cosTheta, float g) {
    float denom = 1.0 + g*g - 2.0*g*cosTheta;
    return (1.0 - g*g) / (4.0 * 3.14159265 * pow(denom, 1.5));
}

void main() {
    vec2 uv = v_TexCoord;
    float depth = texture(uDepth, uv).r;
    vec3 viewPos = reconstructViewPos(uv, depth);
    float dist = length(viewPos);
    float scattering = uFogDensity * exp(-dist * uFogDensity);
    float cosL = dot(normalize(-uLightDir), normalize(-viewPos));
    float phase = phaseHG(cosL, uAnisotropy);
    vec3 color = uFogColor * scattering * phase;
    vec3 prev = texture(uFogHistory, uv).rgb;
    vec3 final = mix(color, prev, 0.6);
    FragColor = vec4(final, 1.0);
}
