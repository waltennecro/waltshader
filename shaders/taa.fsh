#version 330 core
in vec2 v_TexCoord;
out vec4 FragColor;

uniform sampler2D uCurrentFrame;
uniform sampler2D uHistoryFrame;
uniform sampler2D uMotionVec;
uniform float uBlendFactor;

void main() {
    vec2 uv = v_TexCoord;
    vec2 motion = texture(uMotionVec, uv).xy;
    vec2 historyUV = uv + motion;

    vec3 curr = texture(uCurrentFrame, uv).rgb;
    vec3 hist = texture(uHistoryFrame, historyUV).rgb;

    float diff = length(curr - hist);
    float weight = clamp(1.0 - diff * 10.0, 0.0, 1.0);

    vec3 blended = mix(curr, hist, uBlendFactor * weight);
    FragColor = vec4(blended, 1.0);
}
