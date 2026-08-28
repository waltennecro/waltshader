#version 330 core
in vec2 vTexCoord;
out vec4 fragColor;

uniform sampler2D gAlbedoTex;
uniform sampler2D gNormalTex;
uniform sampler2D gMRTex; // metallic/rough/ao
uniform sampler2D gDepth;

uniform vec3 uCamPos;
uniform vec3 uLightDir;
uniform vec3 uLightColor;
uniform float uExposure;
uniform float uGamma;

uniform sampler2DArray uShadowMaps;
uniform int uNumCascades;
uniform float uCascadeSplits[4];
uniform mat4 uLightSpaceMatrix[4];

uniform samplerCube uIrradianceMap;
uniform samplerCube uPrefilterMap;
uniform sampler2D uBrdfLUT;

const float PI = 3.14159265359;
const float EPS = 1e-5;

float DistributionGGX(vec3 N, vec3 H, float roughness) {
    float a = roughness*roughness;
    float a2 = a*a;
    float NdotH = max(dot(N,H), 0.0);
    float NdotH2 = NdotH*NdotH;
    float denom = (NdotH2 * (a2 - 1.0) + 1.0);
    denom = PI * denom * denom + EPS;
    return a2 / denom;
}
float GeometrySchlickGGX(float NdotV, float roughness) {
    float r = (roughness + 1.0);
    float k = (r*r) / 8.0;
    return NdotV / (NdotV * (1.0 - k) + k + EPS);
}
float GeometrySmith(vec3 N, vec3 V, vec3 L, float roughness) {
    float NdotV = max(dot(N,V), 0.0);
    float NdotL = max(dot(N,L), 0.0);
    float ggx1 = GeometrySchlickGGX(NdotV, roughness);
    float ggx2 = GeometrySchlickGGX(NdotL, roughness);
    return ggx1 * ggx2;
}
vec3 FresnelSchlick(float cosTheta, vec3 F0) {
    return F0 + (1.0 - F0) * pow(1.0 - cosTheta, 5.0);
}

vec3 sampleIrradiance(vec3 N) {
    return texture(uIrradianceMap, N).rgb;
}
vec3 sampleSpecularEnv(vec3 R, float roughness) {
    float maxMip = 8.0;
    float mip = roughness * maxMip;
    return textureLod(uPrefilterMap, R, mip).rgb;
}
vec2 sampleBRDFLUT(float NdotV, float roughness) {
    return texture(uBrdfLUT, vec2(NdotV, roughness)).rg;
}

int selectCascade(float viewDepth) {
    for (int i=0;i<uNumCascades;i++){
        if (viewDepth < uCascadeSplits[i]) return i;
    }
    return uNumCascades - 1;
}

float sampleShadowCSM(vec4 worldPos) {
    float viewDepth = abs(worldPos.z);
    int cascade = selectCascade(viewDepth);
    vec4 lightSpacePos = uLightSpaceMatrix[cascade] * vec4(worldPos.xyz, 1.0);
    vec3 proj = lightSpacePos.xyz / lightSpacePos.w;
    vec2 uv = proj.xy * 0.5 + 0.5;
    float depth = proj.z * 0.5 + 0.5;
    if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) return 1.0;
    float visibility = 0.0;
    float texelSize = 1.0 / 1024.0;
    int kernel = 3;
    int samples = 0;
    for (int x=-kernel;x<=kernel;x++){
        for (int y=-kernel;y<=kernel;y++){
            float sdepth = texture(uShadowMaps, vec3(uv + vec2(x,y)*texelSize, float(cascade))).r;
            if (depth - 0.005 > sdepth) {
                visibility += 0.0;
            } else {
                visibility += 1.0;
            }
            samples++;
        }
    }
    return visibility / float(samples);
}

void main() {
    vec3 albedo = pow(texture(gAlbedoTex, vTexCoord).rgb, vec3(2.2));
    vec3 nEncoded = texture(gNormalTex, vTexCoord).rgb * 2.0 - 1.0;
    vec3 N = normalize(nEncoded);
    vec3 mrt = texture(gMRTex, vTexCoord).rgb;
    float metallic = mrt.r;
    float roughness = clamp(mrt.g, 0.05, 1.0);
    float ao = mrt.b;

    vec3 V = normalize(uCamPos - vec3(0.0));
    vec3 L = normalize(-uLightDir);
    vec3 H = normalize(V + L);

    vec3 F0 = mix(vec3(0.04), albedo, metallic);

    float NDF = DistributionGGX(N, H, roughness);
    float G = GeometrySmith(N, V, L, roughness);
    vec3 F = FresnelSchlick(max(dot(H, V), 0.0), F0);

    vec3 numerator = NDF * G * F;
    float denom = 4.0 * max(dot(N, V), 0.0) * max(dot(N, L), 0.0) + EPS;
    vec3 specular = numerator / denom;

    vec3 kS = F;
    vec3 kD = (vec3(1.0) - kS) * (1.0 - metallic);
    vec3 diffuse = albedo / PI;

    float NdotL = max(dot(N, L), 0.0);
    vec3 Lo = (kD * diffuse + specular) * uLightColor * NdotL;

    vec4 dummyWorldPos = vec4(0.0, 0.0, 1.0, 1.0);
    float shadow = sampleShadowCSM(dummyWorldPos);

    vec3 iblSpec = vec3(0.0);
    vec3 iblDiffuse = vec3(0.0);
    {
        vec3 R = reflect(-V, N);
        float NdotV = max(dot(N, V), 0.0);
        float maxMip = 8.0;
        float mip = roughness * maxMip;
        vec3 prefiltered = textureLod(uPrefilterMap, R, mip).rgb;
        vec2 brdf = texture(uBrdfLUT, vec2(NdotV, roughness)).rg;
        vec3 F_env = FresnelSchlick(NdotV, F0);
        iblSpec = prefiltered * (F_env * brdf.x + brdf.y);
        iblDiffuse = texture(uIrradianceMap, N).rgb * albedo;
    }

    vec3 ambient = (iblDiffuse * (1.0 - metallic) + iblSpec) * ao;

    vec3 color = ambient + Lo * shadow;

    const float a = 2.51, b = 0.03, c = 2.43, d = 0.59, e = 0.14;
    color = (color*(a*color + b)) / (color*(c*color + d) + e);

    color = pow(clamp(color, 0.0, 1.0), vec3(1.0 / max(uGamma, 1e-6)));
    fragColor = vec4(color, 1.0);
}
