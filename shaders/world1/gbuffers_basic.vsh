#version 330 compatibility

#include "/lib/world_curvature.glsl"

out vec2 lmcoord;
out vec4 glcolor;

void main() {
	vec4 curvedViewPos = applyWorldCurvatureViewPos(gl_ModelViewMatrix * gl_Vertex);
	gl_Position = gl_ProjectionMatrix * curvedViewPos;
	lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
	glcolor = gl_Color;
}