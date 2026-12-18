#include "/settings.glsl"

#if defined S_VERTEX
    out vec2 texcoord;

    void main() {
        gl_Position = ftransform();
	    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    }

#elif defined S_FRAGMENT
    out vec3 color;

    in vec2 texcoord;

    uniform sampler2D colortex0;

    #if DISTORTION == 1
        void barrelDistortion(inout vec2 screenCoords) {
            vec2 center = (screenCoords * 2.0 - 1.0) / 1.25;
            float radius = DISTORTION_RADIUS + (DISTORTION_STRENGTH * 0.25) * dot(center, center);
            screenCoords = (center * radius) * 0.5 + 0.5;
        }
    #endif

    void main() {
        vec2 finaltexCoord = texcoord;

        #if DISTORTION == 1
            barrelDistortion(finaltexCoord);
        #endif

        color = texture(colortex0, finaltexCoord).rgb;
        if (finaltexCoord.x < 0.0 || finaltexCoord.x > 1.0 || finaltexCoord.y < 0.0 || finaltexCoord.y > 1.0) {
                color = vec3(0.0);
        }

        #if CHROMATIC_ABBERATION == 1
            float rOffset   =  0.009;
            float gOffset =  0.006;
            float bOffset  = -0.006;

            color.r = texture(colortex0, finaltexCoord + vec2(rOffset) * 0.2).r;
            color.g = texture(colortex0, finaltexCoord + vec2(gOffset) * 0.2).g;
            color.b = texture(colortex0, finaltexCoord + vec2(bOffset) * 0.2).b;
        #endif

        #if VIGNETTE == 1
            vec2 screenEdge = abs(finaltexCoord - 0.5);
            vec2 mask = smoothstep(0.5, 0.5 - (VIGNETTE_STRENGTH * 0.05), screenEdge);
            color *= mask.x * mask.y;
        #endif
        
    }

#endif