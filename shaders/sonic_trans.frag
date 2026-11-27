#pragma header

const vec3 offsets = normalize(vec3(5.0, 2.0, 1.0));

uniform float percent;
void main() 
{
    vec2 uv = openfl_TextureCoordv.xy;
    vec4 color = flixel_texture2D(bitmap, uv);


    color.rgb = clamp(color.rgb + (percent * -1.0) * offsets * 8.0, 0.0, 1.0);
    gl_FragColor = color;
}