#version 330 core
in vec2 v_TexCoord;
out vec4 FragColor;

uniform sampler2D uDepth;
uniform sampler2D uPrevCloud;
uniform sampler3D uCurlNoise;
uniform sampler2D uWeatherMap;
uniform vec2 screenSize;
uniform mat4 uInvProjection;
uniform mat4 uInvView;
uniform vec3 uCamPos;
uniform vec3 uLightDir;
uniform float uTime;
uniform float coverage;
uniform float density;
uniform float curlScale;
uniform float stepSize;
uniform int maxSteps;
uniform float temporalBlend;

vec3 reconstructViewPos(vec2 uv, float depth) {
    float z = depth * 2.0 - 1.0;
    vec4 clip = vec4(uv*2.0-1.0, z, 1.0);
    vec4 view = uInvProjection * clip;
    view /= view.w;
    return view.xyz;
}

vec3 sampleCurlNoise(vec3 p) {
    float eps = 1.0/64.0;
    float nx = texture(uCurlNoise, p + vec3(eps,0,0)).r - texture(uCurlNoise, p - vec3(eps,0,0)).r;
    float ny = texture(uCurlNoise, p + vec3(0,eps,0)).r - texture(uCurlNoise, p - vec3(0,eps,0)).r;
    float nz = texture(uCurlNoise, p + vec3(0,0,eps)).r - texture(uCurlNoise, p - vec3(0,0,eps)).r;
    return normalize(vec3(ny - nz, nz - nx, nx - ny));
}

float phaseHG(float cosTheta, float g) {
    float denom = 1.0 + g*g - 2.0*g*cosTheta;
    return (1.0 - g*g) / (4.0 * 3.14159265 * pow(denom, 1.5));
}

void main() {
    vec2 uv = v_TexCoord;
    float sceneDepth = texture(uDepth, uv).r;
    vec3 viewPos = reconstructViewPos(uv, sceneDepth);
    vec3 rayOrigin = uCamPos;
    vec3 viewDir = normalize(viewPos - rayOrigin);

    float t = 0.0;
    vec3 accumColor = vec3(0.0);
    float accumAlpha = 0.0;
    float maxT = 200.0;

    for (int i = 0; i < maxSteps; ++i) {
        if (t > maxT || accumAlpha >= 0.98) break;
        vec3 samplePos = rayOrigin + viewDir * t;
        vec3 npos = samplePos * (1.0 / 1000.0) * curlScale + vec3(uTime * 0.001);
        float noise = texture(uCurlNoise, fract(npos)).r;
        float localDensity = smoothstep(0.4, 0.7, noise) * density * coverage;
        float detail = texture(uCurlNoise, npos * 4.0).r * 0.5;
        float d = clamp(localDensity + detail*0.2, 0.0, 1.0);

        if (d > 0.01) {
            vec3 lightDir = normalize(-uLightDir);
            float cosL = max(dot(lightDir, viewDir), 0.0);
            float phase = phaseHG(cosL, 0.75);
            vec3 inscatter = vec3(1.0) * d * phase;
            float shadow = 1.0 - clamp(d * 0.5, 0.0, 1.0);
            vec3 sampleColor = inscatter * shadow;
            float alpha = 1.0 - exp(-d * stepSize);
            accumColor += (1.0 - accumAlpha) * sampleColor * alpha;
            accumAlpha += (1.0 - accumAlpha) * alpha;
        }
        t += stepSize;
    }

    vec3 prev = texture(uPrevCloud, uv).rgb;
    vec3 final = mix(accumColor, prev, temporalBlend);

    FragColor = vec4(final, accumAlpha);
}
