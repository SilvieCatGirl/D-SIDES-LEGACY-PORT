#pragma header

uniform float dist;

uniform float intensity;

uniform float red;
uniform float green;
uniform float blue;

uniform float red2;
uniform float green2;
uniform float blue2;

void main() 
{
    if (intensity == 0.0)
    {
        gl_FragColor = flixel_texture2D(bitmap, openfl_TextureCoordv);
        return;
    }

    vec4 texColor = flixel_texture2D(bitmap, openfl_TextureCoordv);
    

    float gray = dot(texColor.rgb, vec3(0.299, 0.587, 0.114));
    
    vec3 black = vec3(red2, green2, blue2);
    vec3 redColor = vec3(red, green, blue);
    
    vec3 finalColor = mix(black, redColor, step(dist, gray));
    
    finalColor = mix(texColor.rgb, finalColor, intensity);
    
    gl_FragColor = vec4(finalColor, texColor.a);

}