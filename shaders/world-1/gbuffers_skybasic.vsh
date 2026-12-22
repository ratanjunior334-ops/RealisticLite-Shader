#version 330 compatibility

// ============================================================
// RealisticLite - world-1/gbuffers_skybasic.vsh
// Minimal passthrough vertex shader (The Nether has no sun, moon, or Overworld sky dome).
// ============================================================

out vec4 glcolor;

void main() {
    gl_Position = ftransform();
    glcolor = gl_Color;
}
