// Automatically converted with https://github.com/TheLeerName/ShadertoyToFlixel

#pragma header

#define iResolution vec3(openfl_TextureSize, 0.)
uniform float iTime;
#define iChannel0 bitmap
#define round(a) floor(a+.5)
#define texture flixel_texture2D

uniform vec3 i_colour1;
uniform vec3 i_colour2;
uniform vec3 i_colour3;

// end of ShadertoyToFlixel header

#define pixel_scale 3
#define pi 3.141592
#define tau 6.283185

// Rounded sin
float rsin(float val, float scale) {
    return round(sin(tau * val) * scale);
}

// Rounded cos
float rcos(float val, float scale) {
    return round(cos(tau * val) * scale);
}

// Scanline function
float scanline(float val) {
    return floor(mod(val, 2.0));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    
    // Resize the fragment coordinate and round it down
    // This artificially downscales all coordinates
    vec2 uv = floor(fragCoord / pixel_scale);
    
    // Distort the UV using even patterns
    uv.x += rsin(uv.y / 128.0 + iTime / 6.0, mix(-16.0, 16.0, scanline(uv.y)));
    uv.y += rsin(uv.y / 48.0 + iTime / 8.0, 8.0);
    
    // Pattern (would be a custom texture)
    vec3 col = step(length(uv / 32.0 - round(uv / 32.0)), 0.46) * i_colour1;
    col += scanline(uv.x / 32.0) * i_colour2;
    col += i_colour3;

    // Output to screen
    fragColor = vec4(col, texture(iChannel0, fragCoord / iResolution.xy).a);
    
}

void main() {
	mainImage(gl_FragColor, openfl_TextureCoordv*openfl_TextureSize);
}