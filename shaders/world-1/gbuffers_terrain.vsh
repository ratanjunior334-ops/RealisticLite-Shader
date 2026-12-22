#version 330 compatibility

#include "/lib/world_curvature.glsl"

// ============================================================
// RealisticLite - gbuffers_terrain.vsh
// Outputs view-space normal for lighting in composite.
// ============================================================

// Sun path rotation — tilts the sun's path +10° for diagonal shadows.
// Iris/OptiFine reads this constant and rotates sunPosition + shadowLightPosition
// before they reach any shader. Affects all programs globally.
const float sunPathRotation = 10.0; // Intentional value for the Nether (world-1): 10 degrees (takes precedence over sunPathRotation=30.0 in shaders/shaders.properties under Iris 1.11.4)

// 1. Ingest the block data array from OptiFine/Iris
in vec4 mc_Entity;

out vec2 lmcoord;
out vec2 texcoord;
out vec4 glcolor;
out vec3 viewNormal;
out vec3 viewPos;

// 2. Declare the output variable to carry the ID to the fragment shader
out float blockId;

void main() {
    // 3. Extract the ID (defined in block.properties)
    blockId = mc_Entity.x;

    vec4 rawViewPos    = gl_ModelViewMatrix * gl_Vertex;
    vec4 curvedViewPos = applyWorldCurvatureViewPos(rawViewPos);
    gl_Position        = gl_ProjectionMatrix * curvedViewPos;
    texcoord   = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord    = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    glcolor    = gl_Color;

    // Transform vertex normal to view space for lighting
    viewNormal = normalize(gl_NormalMatrix * gl_Normal);

    // View-space position — used by held-light distance falloff
    // (length(viewPos) = distance from camera to this pixel)
    viewPos = rawViewPos.xyz;
}
