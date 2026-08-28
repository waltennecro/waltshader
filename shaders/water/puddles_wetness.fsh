#version 330 core
in vec2 v_TexCoord;
out vec4 FragColor;

uniform sampler2D uAlbedo;
uniform sampler2D uNormalFlow;
uniform sampler2D uDepth;
uniform sampler2D uCaustics;
uniform vec2 screenSize;
uniform float time;
uniform float puddleScale;
uniform float wetness;
uniform float fresnelBias;

void main() {
    vec2 uv = v_TexCoord;
    vec2 flow = texture(uNormalFlow, uv + vec2(time * 0.05, 0.0)).rg * 2.0 - 1.0;
    vec2 displacedUV = uv + flow * 0.02 * puddleScale;
    vec3 base = texture(uAlbedo, displacedUV).rgb;
    float viewFactor = pow(1.0 - clamp(dot(normalize(vec3(0,0,1)), vec3(0,0,1)), 0.0, 1.0), 5.0);
    float fresnel = fresnelBias + (1.0 - fresnelBias) * viewFactor;
    vec3 caustic = texture(uCaustics, uv * 4.0 + vec2(time * 0.2)).rgb;
    vec3 color = mix(base * (1.0 - wetness), base * 0.6 + caustic * 0.4, wetness);
    color = mix(color, vec3(0.04) + color * 0.2, fresnel);
    FragColor = vec4(color, 1.0);
}
