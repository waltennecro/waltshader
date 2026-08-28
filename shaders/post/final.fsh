#version 330 core
in vec2 v_TexCoord;
out vec4 FragColor;

uniform sampler2D uScene;
uniform sampler2D uBloom;
uniform sampler2D uSSAO;
uniform sampler2D uLUT; 
uniform float exposure;
uniform float gamma;
uniform bool lutEnabled;

vec3 applyLUT(vec3 color) {
    if (!lutEnabled) return color;
    float idx = color.r;
    return texture(uLUT, vec2(idx, 0.5)).rgb;
}

void main() {
    vec2 uv = v_TexCoord;
    vec3 scene = texture(uScene, uv).rgb;
    vec3 bloom = texture(uBloom, uv).rgb;
    float ao = texture(uSSAO, uv).r;

    vec3 color = (scene + bloom) * ao;
    color = color * exposure;

    if (lutEnabled) color = applyLUT(color);
    color = pow(color, vec3(1.0 / gamma));
    FragColor = vec4(color, 1.0);
}
