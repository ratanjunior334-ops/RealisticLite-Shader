#version 330 compatibility

// ============================================================
// RealisticLite - world1/gbuffers_skybasic.vsh
// Minimal passthrough vertex shader (The End sky is rendered fullscreen in world1/deferred.fsh).
// ============================================================

out vec4 glcolor;

void main() {
    gl_Position = ftransform();
    glcolor = gl_Color;
}
