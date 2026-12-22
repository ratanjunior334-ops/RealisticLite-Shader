#version 330 compatibility

// ============================================================
// RealisticLite - world0/deferred.fsh
// Procedural 2D/Quasi-3D Clouds (BSL / MakeUp Ultra Fast / Complementary style)
// + First lighting enhancement pass.
// ============================================================

const float sunPathRotation = 30.0;

uniform sampler2D colortex0;
uniform sampler2D depthtex0;

uniform mat4  gbufferProjectionInverse;
uniform mat4  gbufferModelViewInverse;
uniform vec3  cameraPosition;
uniform vec3  sunPosition;
uniform vec3  upPosition;
uniform float frameTimeCounter;
uniform float rainStrength;

in vec2 texcoord;

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 color;

// ============================================================
// Procedural Cloud Noise (5-octave rotated Value Noise FBM)
// Rotation matrix between octaves eliminates grid alignment.
// ============================================================
const mat2 cloudOctaveRot = mat2(0.80, -0.60, 0.60, 0.80);

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float valueNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    float a = hash21(i);
    float b = hash21(i + vec2(1.0, 0.0));
    float c = hash21(i + vec2(0.0, 1.0));
    float d = hash21(i + vec2(1.0, 1.0));
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// Normalized 5-octave FBM with 8x faster inter-octave morphing (0.016 vs 0.002)
// so both overall cloud silhouettes and smaller puffs visibly reshape over time.
float cloudFBM(vec2 uv, float time) {
    float f = 0.0;
    float amp = 0.5;
    // 8x faster shape-changing shift per octave step
    vec2 shift = vec2(time * 0.016, -time * 0.012);
    for (int i = 0; i < 5; i++) {
        f += amp * valueNoise(uv);
        uv = cloudOctaveRot * uv * 2.03 + shift;
        amp *= 0.5;
    }
    // Normalize by sum of weights (0.5 + 0.25 + 0.125 + 0.0625 + 0.03125 = 0.96875)
    return f / 0.96875;
}

void main() {
    vec4  c     = texture(colortex0, texcoord);
    float depth = texture(depthtex0, texcoord).r;
    bool  isSky = (depth >= 0.9999);

    if (isSky) {
        // Reconstruct view-space and world-space ray directions
        vec4 ndc     = vec4(texcoord * 2.0 - 1.0, 1.0, 1.0);
        vec4 viewPos = gbufferProjectionInverse * ndc;
        viewPos.xyz /= viewPos.w;
        vec3 nViewPos = normalize(viewPos.xyz);

        vec3 worldDir = normalize((gbufferModelViewInverse * vec4(nViewPos, 0.0)).xyz);

        // Render clouds above the horizon (worldDir.y > 0.02)
        if (worldDir.y > 0.02) {
            vec3  sunDir        = normalize(sunPosition);
            vec3  upDir         = normalize(upPosition);
            float SdotU         = dot(sunDir, upDir);
            float sunVisibility = clamp(SdotU + 0.0625, 0.0, 0.125) / 0.125;
            float noonFactor    = sqrt(max(SdotU, 0.0));

            // Spherical dome projection (BSL / MakeUp Ultra Fast technique):
            // Adding 0.12 to worldDir.y curves the cloud layer gently over the
            // horizon and prevents infinite UV stretching near worldDir.y = 0.
            float planeDist = 180.0 / (worldDir.y + 0.12);
            vec2  wind      = vec2(frameTimeCounter * 1.15, frameTimeCounter * 0.38);
            vec2  cloudPos  = worldDir.xz * planeDist + cameraPosition.xz * 0.15 + wind;
            vec2  cloudUV   = cloudPos * 0.0040;

            // Denser, fuller cloud coverage:
            //   - Lowered clear-sky threshold from 0.50 -> 0.41 (~65% sky coverage vs ~34%)
            //   - Tightened ramp span from 0.28 -> 0.18 so cloud cores reach full 1.0 density
            float threshold = mix(0.41, 0.28, rainStrength);
            float rawNoise  = cloudFBM(cloudUV, frameTimeCounter);
            float density   = smoothstep(threshold, threshold + 0.18, rawNoise);

            if (density > 0.001) {
                // Quasi-3D self-shadowing: step toward the active sky light in world space
                vec3  worldSunDir    = normalize((gbufferModelViewInverse * vec4(sunDir, 0.0)).xyz);
                vec3  activeLightDir = (sunVisibility > 0.5) ? worldSunDir : -worldSunDir;
                vec2  lightStep      = normalize(activeLightDir.xz + vec2(1e-4)) * 0.09;
                float sampleToLight  = cloudFBM(cloudUV + lightStep, frameTimeCounter);

                float opticalDepth = clamp((sampleToLight - threshold) * 3.6, 0.0, 1.0);
                float cloudIllum   = clamp(1.0 - opticalDepth * 0.85, 0.0, 1.0);
                cloudIllum        *= mix(1.0, 0.62, density * density);

                // Time-of-day cloud palette (synced with RealisticLite's BSL sky palette)
                float blendLow  = smoothstep(0.0, 0.5, noonFactor);
                float blendHigh = smoothstep(0.5, 1.0, noonFactor);

                vec3 dayLitNoon     = vec3(1.18, 1.13, 1.05);
                vec3 dayLitGolden   = vec3(1.15, 0.86, 0.62);
                vec3 dayLitSunset   = vec3(1.05, 0.62, 0.48);
                vec3 dayLitColor    = mix(mix(dayLitSunset, dayLitGolden, blendLow), dayLitNoon, blendHigh);

                vec3 dayShadowNoon   = vec3(0.54, 0.64, 0.80);
                vec3 dayShadowSunset = vec3(0.42, 0.42, 0.58);
                vec3 dayShadowColor  = mix(dayShadowSunset, dayShadowNoon, noonFactor);

                vec3 nightLitColor    = vec3(0.20, 0.24, 0.32);
                vec3 nightShadowColor = vec3(0.08, 0.10, 0.15);

                vec3 litColor    = mix(nightLitColor, dayLitColor, sunVisibility);
                vec3 shadowColor = mix(nightShadowColor, dayShadowColor, sunVisibility);

                vec3 cloudColor = mix(shadowColor, litColor, cloudIllum);

                // Forward-scattering silver lining near the sun/moon
                float VdotL        = (sunVisibility > 0.5) ? dot(nViewPos, sunDir) : -dot(nViewPos, sunDir);
                float miePhase     = pow(clamp(VdotL, 0.0, 1.0), 6.0);
                float silverLining = miePhase * (1.0 - density * 0.60) * (1.0 - rainStrength * 0.7);
                cloudColor        += litColor * silverLining * 0.55;

                // Overcast rain desaturation
                float cloudLum  = dot(cloudColor, vec3(0.2126, 0.7152, 0.0722));
                vec3  rainCloud = vec3(cloudLum) * vec3(0.70, 0.74, 0.80);
                cloudColor      = mix(cloudColor, rainCloud, rainStrength * 0.75);

                // Fade clouds smoothly into the horizon sky (worldDir.y -> 0.02)
                float horizonFade = smoothstep(0.02, 0.18, worldDir.y);
                float cloudAlpha  = density * horizonFade * 0.96;

                c.rgb = mix(c.rgb, cloudColor, cloudAlpha);
            }
        }
    }

    // First lighting enhancement pass.
    c.rgb = pow(max(c.rgb, vec3(0.0)), vec3(0.95));
    c.rgb = (c.rgb - 0.5) * 1.08 + 0.5;

    // colortex0 is HDR (16-bit float) now — this is an intermediate
    // buffer write, not the final display output, so no clamp here.
    // final.fsh's ACES tonemap is what converts the full HDR range
    // down to [0,1] right before it's shown on screen.
    color = vec4(max(c.rgb, vec3(0.0)), c.a);
}
