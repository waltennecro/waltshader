#version 330 core
in vec2 v_TexCoord;
out vec4 FragColor;

uniform sampler2D uScene;      
uniform sampler2D uDepth;      
uniform sampler2D uNormalTex;  
uniform sampler2D uMRTex;      
uniform mat4 uInverseProjection;
uniform mat4 uInverseView;
uniform vec2 screenSize;
uniform int maxSteps;
uniform float stride;
uniform float thickness; 

vec3 reconstructPosition(vec2 uv, float depth) {
    float z = depth * 2.0 - 1.0;
    vec4 clip = vec4(uv*2.0-1.0, z, 1.0);
    vec4 view = uInverseProjection * clip;
    view /= view.w;
    return view.xyz;
}

void main() {
    vec2 uv = v_TexCoord;
    float depth = texture(uDepth, uv).r;
    vec3 N = normalize(texture(uNormalTex, uv).rgb * 2.0 - 1.0);
    vec3 viewPos = reconstructPosition(uv, depth);
    vec3 V = normalize(-viewPos);

    float roughness = texture(uMRTex, uv).g;

    vec3 R = reflect(V, N);

    vec3 rayOrigin = viewPos;
    vec3 rayDir = R;

    vec3 hitColor = vec3(0.0);
    bool hit = false;
    float t = stride;
    for (int i=0;i<maxSteps;i++){
        vec3 samplePos = rayOrigin + rayDir * t;
        vec4 clipPos = uInverseView * vec4(samplePos, 1.0);
        clipPos = clipPos;
        vec3 ndc = (clipPos.xyz / clipPos.w);
        vec2 sampleUV = ndc.xy * 0.5 + 0.5;
        if (sampleUV.x < 0.0 || sampleUV.x > 1.0 || sampleUV.y < 0.0 || sampleUV.y > 1.0) break;

        float sampleDepth = texture(uDepth, sampleUV).r;
        vec3 sampleViewPos = reconstructPosition(sampleUV, sampleDepth);
        float depthDiff = sampleViewPos.z - samplePos.z;
        if (abs(depthDiff) < thickness) {
            hitColor = texture(uScene, sampleUV).rgb;
            hit = true;
            break;
        }
        t += stride * (1.0 + float(i) * 0.1);
    }

    vec3 sceneColor = texture(uScene, uv).rgb;
    vec3 outColor = mix(sceneColor, hit ? hitColor : sceneColor, hit ? 1.0 : 0.0);
    float reflectance = 1.0 - roughness;
    outColor = mix(sceneColor, outColor, reflectance);

    FragColor = vec4(outColor, 1.0);
}
