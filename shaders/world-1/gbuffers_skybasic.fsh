#version 330 compatibility

// ============================================================
// RealisticLite - world-1/gbuffers_skybasic.fsh
// Minimal passthrough for the Nether (no sun, moon, or sun/moon glare).
// ============================================================

const float sunPathRotation = 10.0; // Intentional value for the Nether (world-1): 10 degrees (takes precedence over sunPathRotation=30.0 in shaders/shaders.properties under Iris 1.11.4)

in vec4 glcolor;

/* RENDERTARGETS: 0,1 */
layout(location = 0) out vec4 color;
layout(location = 1) out vec4 normalOut;

void main() {
    color = glcolor;
    // Sentinel: colortex1.a = 0.0 ("no shadow data")
    normalOut = vec4(0.0);
}
