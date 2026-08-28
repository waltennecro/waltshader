#version 330 core
in vec2 v_TexCoord;
out vec4 FragColor;

uniform sampler2D uScene;
uniform float threshold;
uniform vec2 texelSize;

vec3 tonemap(vec3 c) {
    const float a = 2.51; const float b = 0.03;
    const float c2 = 2.43; const float d = 0.59; const float e = 0.14;
    c = (c*(a*c + b)) / (c*(c2*c + d) + e);
    return clamp(c, 0.0, 1.0);
}

void main() {
    vec2 uv = v_TexCoord;
    vec3 color = texture(uScene, uv).rgb;
    vec3 bright = max((color - vec3(threshold)), vec3(0.0));
    vec3 sum = vec3(0.0);
    float kernel[4] = float[4](0.4, 0.3, 0.2, 0.1);
    for (int i=0;i<4;i++){
        vec2 o = vec2(float(i)+1.0) * texelSize * 2.0;
        sum += texture(uScene, uv + vec2(o.x, o.y)).rgb * kernel[i];
        sum += texture(uScene, uv - vec2(o.x, o.y)).rgb * kernel[i];
    }
    vec3 bloom = sum * 0.5;
    vec3 finalColor = tonemap(color + bloom);
    FragColor = vec4(finalColor,1.0);
}
