#version 330 core
in vec2 vTexCoord;
in vec3 vWorldPos;
in vec3 vNormal;
in mat3 vTBN;

layout(location = 0) out vec4 gAlbedo;   // RGB albedo, A = emissive mask
layout(location = 1) out vec4 gNormal;   // XYZ normal (world or view), W = unused
layout(location = 2) out vec4 gMR;       // R = metallic, G = roughness, B = ambient occlusion, A = unused

uniform sampler2D texture_albedo;
uniform sampler2D texture_normal;
uniform sampler2D texture_mr; // metallic/rough map
uniform sampler2D texture_ao;
uniform sampler2D texture_emissive;

void main() {
    vec3 albedo = pow(texture(texture_albedo, vTexCoord).rgb, vec3(2.2));
    vec3 nmap = texture(texture_normal, vTexCoord).xyz * 2.0 - 1.0;
    vec3 normalTS = normalize(nmap);
    vec3 N = normalize(vTBN * normalTS);

    float metallic = texture(texture_mr, vTexCoord).r;
    float roughness = texture(texture_mr, vTexCoord).g;
    float ao = texture(texture_ao, vTexCoord).r;
    vec3 emissive = texture(texture_emissive, vTexCoord).rgb;

    gAlbedo = vec4(albedo, length(emissive) > 0.001 ? 1.0 : 0.0);
    gNormal = vec4(normalize(N) * 0.5 + 0.5, 1.0);
    gMR = vec4(metallic, roughness, ao, 1.0);
}
