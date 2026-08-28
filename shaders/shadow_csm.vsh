#version 330 core
layout(location=0) in vec3 inPosition;
uniform mat4 model;
uniform mat4 lightViewProj; // set per-cascade before render
void main() {
    gl_Position = lightViewProj * model * vec4(inPosition, 1.0);
}
