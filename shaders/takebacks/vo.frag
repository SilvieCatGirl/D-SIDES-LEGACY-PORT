#pragma header

uniform float uTime;
uniform float uSpeed;
uniform float vertical_o;
uniform bool isNOTLoop;

void main() {
    vec2 uv = openfl_TextureCoordv;
    
    uv.y += sin(uv.y + uTime * uSpeed) * vertical_o;
    if (!isNOTLoop) uv.y = fract(uv.y);

    gl_FragColor = flixel_texture2D(bitmap, uv);
}