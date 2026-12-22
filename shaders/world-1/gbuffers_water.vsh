#version 330 compatibility

#include "/lib/world_curvature.glsl"

// ============================================================
// RealisticLite - gbuffers_water.vsh  (v1.6, Water colour/opacity tuning)
//
// WHY THIS FILE EXISTS:
//   RealisticLite previously had no gbuffers_water program, so all
//   water fell through the Iris fallback chain
//     gbuffers_water -> gbuffers_terrain -> gbuffers_textured
//   and was rendered by gbuffers_terrain.fsh — which just multiplied
//   (texture * lightmap * vertexcolor). That gave vanilla blue water
//   at vanilla opacity.
// ============================================================

// Sun path rotation — tilts the sun's path +10° for diagonal shadows.
// Iris/OptiFine reads this constant and rotates sunPosition + shadowLightPosition
// before they reach any shader. Affects all programs globally.
const float sunPathRotation = 10.0; // Intentional value for the Nether (world-1): 10 degrees (takes precedence over sunPathRotation=30.0 in shaders/shaders.properties under Iris 1.11.4)

out vec2 lmcoord;
out vec2 texcoord;
out vec4 glcolor;
out vec3 viewNormal;
out vec3 viewPos;

void main() {
    vec4 rawViewPos    = gl_ModelViewMatrix * gl_Vertex;
    vec4 curvedViewPos = applyWorldCurvatureViewPos(rawViewPos);
    gl_Position        = gl_ProjectionMatrix * curvedViewPos;
    texcoord   = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord    = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    glcolor    = gl_Color;

    // View-space position — fragment shader needs this for:
    //   - length(viewPos)    = distance from camera (for distance-based effects)
    viewPos = rawViewPos.xyz;

    // Transform vertex normal to view space (same as gbuffers_terrain.vsh).
    viewNormal = normalize(gl_NormalMatrix * gl_Normal);
}
