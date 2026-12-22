#version 330 compatibility

#include "/lib/world_curvature.glsl"

// ============================================================
// RealisticLite - gbuffers_block.vsh
// Block entities (chests, barrels, etc.) — normal output
// for lighting. Same pattern as gbuffers_terrain.
// ============================================================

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
    viewNormal = normalize(gl_NormalMatrix * gl_Normal);
    viewPos    = rawViewPos.xyz;
}
