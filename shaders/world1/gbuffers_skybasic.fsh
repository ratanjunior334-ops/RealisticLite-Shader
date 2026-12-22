#version 330 compatibility

// ============================================================
// RealisticLite - world1/gbuffers_skybasic.fsh
// Minimal passthrough for the End (no sun, moon, or sun/moon glare;
// the full End sky and stars are rendered in world1/deferred.fsh).
// ============================================================

in vec4 glcolor;

/* RENDERTARGETS: 0,1 */
layout(location = 0) out vec4 color;
layout(location = 1) out vec4 normalOut;

void main() {
    color = glcolor;
    // Sentinel: colortex1.a = 0.0 ("no shadow data")
    normalOut = vec4(0.0);
}
