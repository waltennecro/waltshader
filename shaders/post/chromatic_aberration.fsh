#version 330 core
in vec2 v_TexCoord;
out vec4 FragColor;

uniform sampler2D uScene;
uniform float amount;

vec3 sampleChromatic(vec2 uv, float a) {
    float r = texture(uScene, uv + vec2(a, 0.0)).r;
    float g = texture(uScene, uv).g;
    float b = texture(uScene, uv - vec2(a,0.0)).b;
    return vec3(r,g,b);
}

void main() {
    vec2 uv = v_TexCoord;
    vec3 col = sampleChromatic(uv, amount * (1.0 - length(uv - 0.5)*2.0));
    FragColor = vec4(col,1.0);
}
