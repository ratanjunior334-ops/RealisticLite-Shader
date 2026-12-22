// ============================================================
// RealisticLite - lib/world_outline.glsl
// Bright convex-edge World Outline (Inspired and Adapted from
// Complementary Reimagined).
// Uses a 4-tap diagonal reciprocal-depth Laplacian on depthtex0
// so flat angled planes cancel to 0 and only convex outer block
// edges / silhouettes brighten.
// ============================================================

#ifndef WORLD_OUTLINE_GLSL
#define WORLD_OUTLINE_GLSL

#define WORLD_OUTLINE // Enable bright block edge outlines (ON by default)
//#define WORLD_OUTLINE_SCALED // Scale outline thickness with distance (OFF by default)
#define WORLD_OUTLINE_THICKNESS 1 // [1 2 3 4]
#define WORLD_OUTLINE_I 1.50 // [0.50 0.55 0.60 0.65 0.70 0.75 0.80 0.85 0.90 0.95 1.00 1.10 1.20 1.30 1.40 1.50 1.60 1.70 1.80 1.90 2.00 2.20 2.40 2.60 2.80 3.00 3.25 3.50 3.75 4.00]

#ifdef WORLD_OUTLINE
uniform float near;
uniform float viewWidth;
uniform float viewHeight;
#ifdef WORLD_OUTLINE_SCALED
uniform float aspectRatio;
uniform mat4  gbufferProjection;
#endif

float getWorldOutlineLinearDepth(float depth) {
    return (2.0 * near) / (far + near - depth * (far - near));
}

void doWorldOutline(inout vec3 color, float rawDepth, vec2 uv, float dither) {
    float linearZ0 = getWorldOutlineLinearDepth(rawDepth);

    #ifndef WORLD_OUTLINE_SCALED
        vec2 scale = vec2(1.0 / viewWidth, 1.0 / viewHeight);
    #else
        float scm       = 0.005;
        float fovScale  = gbufferProjection[1][1];
        float distScale = max((far - near) * linearZ0 + near, 3.0);
        vec2  scale     = vec2(scm / aspectRatio, scm) * fovScale / distScale;
        scale          *= 0.99 + 0.2 * dither;
    #endif

    // Fix screen edges
    vec2  texCoordDirection = sign(uv - vec2(0.5));
    vec2  checkCoord        = uv + scale * vec2(texCoordDirection.x * float(WORLD_OUTLINE_THICKNESS),
                                                texCoordDirection.y * float(WORLD_OUTLINE_THICKNESS));
    vec2  absCheckCoord     = abs(checkCoord - vec2(0.5));
    float outlineMult       = max(0.0, 0.5 - max(absCheckCoord.x, absCheckCoord.y));
          outlineMult       = min(1.0, outlineMult * 0.1 / (scale.x * float(WORLD_OUTLINE_THICKNESS)));

    if (outlineMult < 0.0001) return;

    outlineMult *= 0.25;

    float t  = float(WORLD_OUTLINE_THICKNESS);
    float r0 = 1.0 / getWorldOutlineLinearDepth(texture(depthtex0, uv + vec2(-t, -t) * scale).r);
    float r1 = 1.0 / getWorldOutlineLinearDepth(texture(depthtex0, uv + vec2(-t,  t) * scale).r);
    float r2 = 1.0 / getWorldOutlineLinearDepth(texture(depthtex0, uv + vec2( t, -t) * scale).r);
    float r3 = 1.0 / getWorldOutlineLinearDepth(texture(depthtex0, uv + vec2( t,  t) * scale).r);
    float rA = 0.25 * (r0 + r1 + r2 + r3);
    float slope = (1.0 / linearZ0 - rA) * (linearZ0 * linearZ0);

    float threshold = linearZ0 / 2000.0 * t;
    float outline   = clamp(slope / threshold, 0.0, 1.0) * WORLD_OUTLINE_I;

    outline *= outlineMult;

    color += min(color * outline, vec3(outline));
}
#endif // WORLD_OUTLINE

#endif // WORLD_OUTLINE_GLSL
