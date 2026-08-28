#version 330 core
uniform samplerCube uIrradianceMap;
uniform samplerCube uPrefilterMap;
uniform sampler2D uBrdfLUT;
const float PI = 3.14159265359;

vec3 sampleIrradiance(vec3 N) {
    return texture(uIrradianceMap, N).rgb;
}

vec3 sampleSpecularEnv(vec3 R, float roughness, out float mipLevelUsed) {
    float maxMip = 8.0;
    float mip = roughness * maxMip;
    mipLevelUsed = mip;
    return textureLod(uPrefilterMap, R, mip).rgb;
}

vec2 integrateBRDF(float NdotV, float roughness) {
    vec2 uv = vec2(NdotV, roughness);
    return texture(uBrdfLUT, uv).rg;
}

vec3 calcIBL(vec3 N, vec3 V, vec3 F0, float metallic, vec3 albedo, float roughness) {
    vec3 irradiance = sampleIrradiance(N);
    vec3 kd = (1.0 - F0) * (1.0 - metallic);
    vec3 diffuse = irradiance * albedo;

    vec3 R = reflect(-V, N);
    float mipUsed;
    vec3 prefilteredColor = sampleSpecularEnv(R, roughness, mipUsed);
    float NdotV = max(dot(N, V), 0.0);
    vec2 brdf = integrateBRDF(NdotV, roughness);
    vec3 specular = prefilteredColor * (F0 * brdf.x + brdf.y);

    return kd * diffuse + specular;
}
