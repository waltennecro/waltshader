#version 330 core
in vec2 v_TexCoord;
out vec4 FragColor;

uniform sampler2D uDepth;
uniform sampler2D uNormal;
uniform vec2 screenSize;
uniform float radius;
uniform float bias;

vec3 reconstructViewPos(vec2 uv, float depth) {
    return vec3(0.0);
}

void main() {
    FragColor = vec4(1.0);
}
