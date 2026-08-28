#version 330 core
in vec2 v_TexCoord;
out vec4 FragColor;

uniform sampler2D uDepth;
uniform sampler2D uNormal;
uniform sampler2D uAlbedo;
uniform sampler2D uMRTex;
uniform mat4 uInvProjection;
uniform mat4 uInvView;
uniform vec2 screenSize;
uniform int samples;
uniform float radius;

vec3 reconstructViewPos(vec2 uv, float depth) {
    float z = depth * 2.0 - 1.0;
    vec4 clip = vec4(uv*2.0-1.0, z, 1.0);
    vec4 view = uInvProjection * clip;
    view /= view.w;
    return view.xyz;
}

void main() {
    vec2 uv = v_TexCoord;
    float depth = texture(uDepth, uv).r;
    vec3 P = reconstructViewPos(uv, depth);
    vec3 N = normalize(texture(uNormal, uv).rgb * 2.0 - 1.0);

    float occlusion = 0.0;
    for (int i=0; i<samples; ++i) {
        float angle = float(i) / float(samples) * 6.283185;
        vec2 dir = vec2(cos(angle), sin(angle));
        vec2 sampleUV = uv + dir * (radius / screenSize);
        float sDepth = texture(uDepth, sampleUV).r;
        vec3 Ps = reconstructViewPos(sampleUV, sDepth);
        float d = max(0.0, dot(N, normalize(Ps - P)));
        float range = length(Ps - P);
        occlusion += (d > 0.0 ? 1.0 - smoothstep(0.0, radius, range) : 0.0);
    }
    occlusion = 1.0 - (occlusion / float(samples));
    vec3 albedo = texture(uAlbedo, uv).rgb;
    FragColor = vec4(albedo * occlusion, 1.0);
}
