#version 330 core
in vec2 v_TexCoord;
out vec4 FragColor;

uniform sampler2D uScene;
uniform float grainAmount;
uniform float time;

float rand(vec2 co) {
    return fract(sin(dot(co.xy ,vec2(12.9898,78.233))) * 43758.5453);
}

void main() {
    vec2 uv = v_TexCoord;
    vec3 color = texture(uScene, uv).rgb;
    float g = rand(uv * vec2(1920.0,1080.0) + time) * 2.0 - 1.0;
    color += g * grainAmount;
    FragColor = vec4(color, 1.0);
}
