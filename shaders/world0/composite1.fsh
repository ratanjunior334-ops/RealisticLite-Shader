#version 330 compatibility

// ============================================================
// RealisticLite - world0/composite1.fsh  (Block ID + Sun Bloom — bright-pass)
// ============================================================
// Bright-pass extraction with two clean, non-overlapping gates:
//   1. Block light sources: gated by the isLightSource flag in
//      colortex2.b (0.5 sentinel written by gbuffers_terrain.fsh
//      for ID 105 blocks only), modulated by luminance.
//   2. Overworld sun + inner sun glare: gated on sky pixels
//      (depthtex0 >= 0.9999) while the sun is visible, extracting
//      only HDR radiance above normal sky/cloud brightness and
//      softly compressing peak sun-disc radiance so the 9-tap
//      Gaussian blur produces a smooth halo without box edges.
// ============================================================

const float sunPathRotation = 30.0;

uniform sampler2D colortex0;
uniform sampler2D colortex2;
uniform sampler2D depthtex0;

uniform vec3 sunPosition;
uniform vec3 upPosition;

in vec2 texcoord;

/* RENDERTARGETS: 3 */
layout(location = 0) out vec4 bloom;

void main() {
    vec3  c         = texture(colortex0, texcoord).rgb;
    float depth     = texture(depthtex0, texcoord).r;
    bool  isSky     = (depth >= 0.9999);
    float luminance = dot(c, vec3(0.2126, 0.7152, 0.0722));

    vec3 bloomOut = vec3(0.0);

    if (isSky) {
        // Sun visibility matches gbuffers_skybasic / composite.fsh
        vec3  sunDir        = normalize(sunPosition);
        vec3  upDir         = normalize(upPosition);
        float SdotU         = dot(sunDir, upDir);
        float sunVisibility = clamp(SdotU + 0.0625, 0.0, 0.125) / 0.125;

        // Threshold above max blue sky (~0.81) and normal lit noon clouds (~1.23)
        // so only the sun disc and bright inner sun glare trigger bloom.
        float sunMask = smoothstep(1.35, 2.5, luminance) * sunVisibility;

        // Softly compress extreme HDR sun-disc peaks (preserves hue, prevents
        // hard-edged blur boxes from the 9-tap Gaussian kernel).
        vec3 compressed = c / (1.0 + luminance * 0.125);
        bloomOut = compressed * sunMask;
    } else {
        // Read the material flag from colortex2.b (.z channel).
        // gbuffers_terrain writes:
        //   0.0 = default, 0.5 = light source (ID 105), 1.0 = foliage (ID 101)
        // Only 0.5 (light source) triggers bloom. The range check
        // (flag > 0.4 && flag < 0.6) ensures only the 0.5 sentinel blooms —
        // foliage (1.0) and default (0.0) do NOT bloom.
        float materialFlag  = texture(colortex2, texcoord).b;
        float isLightSource = (materialFlag > 0.4 && materialFlag < 0.6) ? 1.0 : 0.0;

        // Soft luminance modulation:
        //   - Dim torch (lum ~0.3) → ~0.27 bloom factor
        //   - Bright sea lantern (lum ~1.5) → 1.0 bloom factor
        //   - Very dim redstone torch (lum ~0.15) → 0.0 (too dim to bloom)
        float amount = isLightSource * smoothstep(0.2, 0.8, luminance);
        bloomOut = c * amount;
    }

    bloom = vec4(bloomOut, 1.0);
}
