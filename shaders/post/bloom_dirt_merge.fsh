#version 330 core
in vec2 v_TexCoord;
out vec4 FragColor;

uniform sampler2D uBloom;
uniform sampler2D uDirt;
uniform float dirtIntensity;

void main() {
    vec3 bloom = texture(uBloom, v_TexCoord).rgb;
    vec3 dirt = texture(uDirt, v_TexCoord).rgb;
    vec3 outc = bloom + bloom * dirt * dirtIntensity;
    FragColor = vec4(outc,1.0);
}
