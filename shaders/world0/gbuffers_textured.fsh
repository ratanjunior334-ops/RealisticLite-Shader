#version 330 compatibility

uniform sampler2D lightmap;
uniform sampler2D gtexture;

uniform float alphaTestRef = 0.1;

#ifdef IS_IRIS
uniform int renderStage;
#endif

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;

/* RENDERTARGETS: 0,1 */
layout(location = 0) out vec4 color;
layout(location = 1) out vec4 normalOut;

void main() {
        #ifdef IS_IRIS
        // Hide vanilla cloud mesh so only the procedural shader clouds in deferred.fsh are shown
        if (renderStage == MC_RENDER_STAGE_CLOUDS) {
                discard;
        }
        #endif

        color = texture(gtexture, texcoord) * glcolor;
        color *= texture(lightmap, lmcoord);
        if (color.a < alphaTestRef) {
                discard;
        }

        normalOut = vec4(0.0);
}
