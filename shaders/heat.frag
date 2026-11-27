// Automatically converted with https://github.com/TheLeerName/ShadertoyToFlixel

#pragma header

#define iResolution vec3(openfl_TextureSize, 0.)
uniform float iTime;
uniform float force;
#define iChannel0 bitmap
#define texture flixel_texture2D

// end of ShadertoyToFlixel header

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    float POWER = 0.05 * force; // How much the effect can spread horizontally
    float VERTICAL_SPREAD = 3.0; // How vertically is the sin wave spread
    float ANIM_SPEED = 0.1; // Animation speed
    
    vec2 uv = fragCoord.xy / iResolution.xy;
    float y = (uv.y + iTime * ANIM_SPEED) * VERTICAL_SPREAD;
    
    uv.x += (sin(y) + sin(y * 10.0) * 0.2 + sin(y * 50.0) * 0.03) * POWER * sin(uv.y * 3.14) * sin(iTime); 
    
    fragColor = texture(iChannel0, uv);
}

void main() 
{
    mainImage(gl_FragColor, openfl_TextureCoordv * openfl_TextureSize);
}