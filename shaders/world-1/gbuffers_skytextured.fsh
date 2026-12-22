#version 330 compatibility

// ============================================================
// RealisticLite - world-1/gbuffers_skytextured.fsh
// Minimal passthrough for the Nether (no sun or moon rendering).
// ============================================================

const float sunPathRotation = 10.0; // Intentional value for the Nether (world-1): 10 degrees (takes precedence over sunPathRotation=30.0 in shaders/shaders.properties under Iris 1.11.4)

uniform sampler2D gtexture;

in vec2 texcoord;
in vec4 glcolor;

/* RENDERTARGETS: 0,1 */
layout(location = 0) out vec4 color;
layout(location = 1) out vec4 normalOut;

void main() {
    color = texture(gtexture, texcoord) * glcolor;
    if (color.a < 0.1) discard;

    // Sentinel: colortex1.a = 0.0 ("no shadow data")
    normalOut = vec4(0.0);
}
