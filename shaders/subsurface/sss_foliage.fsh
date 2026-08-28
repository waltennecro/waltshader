#version 330 core
in vec2 v_TexCoord;
in vec3 vNormal;
in mat3 vTBN;
out vec4 FragColor;

uniform sampler2D uAlbedo;
uniform sampler2D uTranslucency;
uniform vec3 uLightDir;
uniform vec3 uLightColor;
uniform float uSSSRadius;
uniform float uSSSScale;

void main() {
    vec3 albedo = pow(texture(uAlbedo, v_TexCoord).rgb, vec3(2.2));
    float trans = texture(uTranslucency, v_TexCoord).r;
    vec3 N = normalize(vNormal);
    float NdotL = max(dot(N, -uLightDir), 0.0);
    vec3 sss = albedo * trans * uSSSScale * smoothstep(0.0, 1.0, NdotL);
    vec3 direct = albedo * NdotL * uLightColor;
    vec3 color = direct + sss;
    FragColor = vec4(color, 1.0);
}
