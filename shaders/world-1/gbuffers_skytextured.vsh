#version 330 compatibility

// ============================================================
// RealisticLite - world-1/gbuffers_skytextured.vsh
// Minimal passthrough vertex shader (no sun or moon in the Nether).
// ============================================================

out vec2 texcoord;
out vec4 glcolor;

void main() {
    gl_Position = ftransform();
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    glcolor  = gl_Color;
}
