#pragma header
//https://www.shadertoy.com/view/wsdfDn

uniform float iTime;
uniform vec3 i_colour1;
uniform vec3 i_colour2;

vec2 fragCoord = openfl_TextureCoordv * openfl_TextureSize;


void main()
{
    vec2 p = openfl_TextureCoordv;
    vec2 uv = fragCoord - vec2(openfl_TextureSize.xy / 2.0);

    uv = vec2(2.0) * uv / openfl_TextureSize.y;

       float magnitude = length(uv);

    uv = uv / (vec2(1.0) + length(uv));

    float pixel = 0.0;
    if (mod(fragCoord.x, 2.0) < 1.0)
    {
        uv.x = uv.x + (0.1 * sin(uv.y * 10.0)) * sin(iTime);
        pixel = sign((mod(uv.y + iTime * 0.04, 0.2) - 0.1)) * sign((mod(uv.x + (iTime * 0.12), 0.2) - 0.1));
    }
    else
    {
        uv.x = uv.x + (-0.1 * sin(uv.y * 10.0)) * sin(iTime);
        pixel = sign((mod(uv.y + iTime * -0.05, 0.2) - 0.1)) * sign((mod(uv.x + (iTime * -0.2), 0.2) - 0.1));
    }

    float alpha = flixel_texture2D(bitmap, p).a;

    gl_FragColor  = vec4(i_colour1, alpha);
    if (pixel == 1.0)
    {
        gl_FragColor  = vec4(i_colour2, alpha);
    }
}