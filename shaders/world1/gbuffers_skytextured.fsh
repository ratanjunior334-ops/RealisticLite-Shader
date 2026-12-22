#version 330 compatibility

// ============================================================
// RealisticLite - world1/gbuffers_skytextured.fsh
// Minimal passthrough for the End (no sun or moon rendering;
// the full End sky is rendered in world1/deferred.fsh).
// ============================================================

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
