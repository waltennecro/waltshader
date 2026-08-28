#version 330 core
in vec2 v_TexCoord;
out vec4 FragColor;

uniform sampler2D uBloom;
uniform sampler2D uDirt;
uniform sampler2D uBrightness;
uniform float flareThreshold;
uniform float flareIntensity;

void main() {
    vec3 bright = texture(uBrightness, v_TexCoord).rgb;
    float lum = max(max(bright.r, bright.g), bright.b);
    vec3 flare = vec3(0.0);
    if (lum > flareThreshold) {
        vec2 uv = v_TexCoord;
        for (int i=1;i<=6;i++){
            vec2 off = (uv - 0.5) * (float(i) * 0.02);
            flare += texture(uBrightness, uv - off).rgb * (0.12 / float(i));
        }
        flare *= flareIntensity;
    }
    vec3 dirt = texture(uDirt, v_TexCoord).rgb;
    vec3 outcol = texture(uBloom, v_TexCoord).rgb + flare * dirt;
    FragColor = vec4(outcol,1.0);
}
