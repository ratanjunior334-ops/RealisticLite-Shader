// ============================================================
// RealisticLite - lib/world_curvature.glsl
// Configurable World Curvature (Upward / Downward)
// ============================================================

#ifndef WORLD_CURVATURE_GLSL
#define WORLD_CURVATURE_GLSL

//#define WORLD_CURVATURE // Enable world curvature (OFF by default)
#define WORLD_CURVATURE_DIRECTION 0 // [0 1] 0 = Upward, 1 = Downward
#define WORLD_CURVATURE_RADIUS 3500 // [500 750 1000 1250 1500 1750 2000 2250 2500 2750 3000 3250 3500 3750 4000 4500 5000 5500 6000 6500 7000 7500 8000 9000 10000 11000 12000]

// Signed vertical Y offset based on horizontal squared distance from the player.
// Positive for Upward curvature (0), negative for Downward curvature (1).
float getWorldCurvatureOffset(vec2 playerXZ) {
#ifdef WORLD_CURVATURE
    float dir = (WORLD_CURVATURE_DIRECTION == 0) ? 1.0 : -1.0;
    return dir * (dot(playerXZ, playerXZ) / float(WORLD_CURVATURE_RADIUS));
#else
    return 0.0;
#endif
}

// Removes the curvature offset from a player-centered world position
// (used when reconstructing world positions from depthtex0 for shadow lookups).
vec3 uncurvePlayerPos(vec3 playerPos) {
#ifdef WORLD_CURVATURE
    playerPos.y -= getWorldCurvatureOffset(playerPos.xz);
#endif
    return playerPos;
}

#ifndef WORLD_CURVATURE_NO_UNIFORMS
uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;

// Curves a view-space vertex position upward or downward in player-centered
// world space, then transforms it back into view space for projection.
vec4 applyWorldCurvatureViewPos(vec4 viewPos) {
#ifdef WORLD_CURVATURE
    vec4 playerPos = gbufferModelViewInverse * viewPos;
    playerPos.y += getWorldCurvatureOffset(playerPos.xz);
    return gbufferModelView * playerPos;
#else
    return viewPos;
#endif
}
#endif

#endif // WORLD_CURVATURE_GLSL
