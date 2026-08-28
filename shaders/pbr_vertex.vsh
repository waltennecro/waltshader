#version 330 core
layout(location = 0) in vec3 inPosition;
layout(location = 1) in vec2 inTexCoord;
layout(location = 2) in vec3 inNormal;
layout(location = 3) in vec4 inTangent; // w = bitangent sign

out vec2 vTexCoord;
out vec3 vViewPos;
out vec3 vWorldPos;
out vec3 vNormal;
out mat3 vTBN;

uniform mat4 model;
uniform mat4 view;
uniform mat4 projection;

void main() {
    vec4 worldPos = model * vec4(inPosition, 1.0);
    vWorldPos = worldPos.xyz;
    mat4 invView = inverse(view);
    vViewPos = (invView * vec4(0.0,0.0,0.0,1.0)).xyz;
    vTexCoord = inTexCoord;
    vNormal = normalize(mat3(model) * inNormal);

    vec3 T = normalize(mat3(model) * inTangent.xyz);
    vec3 N = normalize(mat3(model) * inNormal);
    vec3 B = cross(N, T) * inTangent.w;
    vTBN = mat3(T, B, N);

    gl_Position = projection * view * worldPos;
}
