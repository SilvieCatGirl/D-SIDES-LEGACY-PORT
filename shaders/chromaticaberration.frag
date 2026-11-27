// Automatically converted with https://github.com/TheLeerName/ShadertoyToFlixel

#pragma header

uniform float iTime;
uniform float distortValue;

// end of ShadertoyToFlixel header

void mainImage( out vec4 fragColor, in vec2 fragCoord )
{
    // Normalized pixel coordinates (from 0 to 1)
    vec2 uv = fragCoord / openfl_TextureSize.xy;
    
    float time = iTime / 10.0;
    
    vec2 warpedUv = uv;
    
    // not for hw but i kind of like it, it looks like a hydraulic press
    float distort = 1.0;
    
    warpedUv = mix(uv, warpedUv,distort); 
    
    vec2 offset1 = vec2(0.000 * distortValue, 0.0);
    vec2 offset2 = vec2(0.001 * distortValue, 0.0);
    vec2 offset3 = vec2(0.002 * distortValue, 0.0);
    
    float r = flixel_texture2D(bitmap, warpedUv + offset1).r;
    float g = flixel_texture2D(bitmap, warpedUv + offset2).g;
    float b = flixel_texture2D(bitmap, warpedUv + offset3).b;
                          
    vec3 col = vec3(r, g, b);

    // Output to screen
    fragColor = vec4(col, flixel_texture2D(bitmap, fragCoord / openfl_TextureSize.xy).a);
}

void main() {
    mainImage(gl_FragColor, openfl_TextureCoordv * openfl_TextureSize);
}