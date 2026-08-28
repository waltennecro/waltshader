#version 330 core
in vec2 v_TexCoord;
out vec4 FragColor;

uniform sampler2D gNormalTex;
uniform sampler2D depthTex;
uniform vec2 screenSize;
uniform float radius;
uniform float bias;

float getDepth(vec2 uv) {
    return texture(depthTex, uv).r;
}

void main() {
    vec2 uv = v_TexCoord;
    float depth = getDepth(uv);
    vec3 normal = normalize(texture(gNormalTex, uv).rgb * 2.0 - 1.0);

    float occlusion = 0.0;
    int samples = 16;
    for (int i = 0; i < samples; ++i) {
        float ang = float(i) * 3.14159265 * 2.0 / float(samples);
        vec2 offset = vec2(cos(ang), sin(ang)) * (radius / screenSize);
        float sampleDepth = getDepth(uv + offset);
        float rangeDiff = sampleDepth - depth;
        float ao = clamp((rangeDiff - bias) * 20.0, 0.0, 1.0);
        occlusion += ao;
    }
    occlusion = 1.0 - (occlusion / float(samples));
    FragColor = vec4(vec3(occlusion), 1.0);
}
