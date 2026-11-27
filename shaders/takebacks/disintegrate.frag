#pragma header
// taken from https://www.shadertoy.com/view/WlBfWR (and modified a bit)

vec4 color1 = vec4 (0.867, 0.675, 0.557, 1.0);
vec4 color2 = vec4 (0.871, 0.843, 0.804, 1.0);

float w = 0.008; // width of grid (UV coords)
float shrinkSpeed = 0.7; // shrinking
float lineSpeed = 0.2; // line scan
float fadeSpeed = 1.0; // color fade

uniform float iTime;

#define SEED 987654.321

int imod(int a, int b)
{
    return a - (a / b) * b;
}

float randFloat(in vec2 vec, in float seed)
{
    return fract(sin(vec.x*99.9+vec.y)*seed);
}

// tint the sprite pixel, keeping its alpha (handles premultiplied alpha)
vec4 tintSprite(vec4 img, vec4 tint, float t)
{
    vec3 base = img.a > 0.0 ? img.rgb / img.a : img.rgb;
    vec3 rgb = mix(base, tint.rgb, t);
    return vec4(rgb * img.a, img.a);
}

void main()
{
    vec2 uv = openfl_TextureCoordv;
    vec4 img = flixel_texture2D(bitmap, uv.xy);

    // nothing to disintegrate on empty pixels
    if (img.a <= 0.0) {
        gl_FragColor = vec4(0.0);
        return;
    }

    float h = w * (openfl_TextureSize.x/openfl_TextureSize.y);

    uv.x /= w;
    uv.y /= h;

    if (imod(int(uv.y), 4) > 1) uv.x += 2.0;

    vec2 local = fract(uv);
    int xg = int(uv.x);
    int yg = int(uv.y);

    float line = iTime * lineSpeed * (1.0/h);

    vec4 color = vec4(0.0); // transparent by default

    if (yg/2 > int(line/2.0)) {
        // scan line hasn't reached here yet: untouched sprite
        color = img;
    }
    else {
        int xp = imod(xg, 4);
        int yp = imod(yg, 2);
        if (yp == 0) {
            if (xp == 0 || xp == 1) local.y = 1.0 - local.y;
            if (xp == 1 || xp == 2) local.x = 1.0 - local.x;
        }
        else if (yp == 1) {
            if (xp == 1 || xp == 2) local.x = 1.0 - local.x;
            if (xp == 2 || xp == 3) local.y = 1.0 - local.y;
        }

        float rscale = 0.0;
        if (xp < 2) rscale = randFloat(vec2(xg,yg/2), SEED);
        else rscale = randFloat(vec2(xg/2,yg), SEED);

        float nrscale = 0.0;
        if (xp < 2) {
            if (yp == 1) {
                if (imod(yg/2, 2) == 0) nrscale = randFloat(vec2(xg/2+1,yg+1), SEED);
                else nrscale = randFloat(vec2(xg/2-1,yg+1), SEED);
            }
            else {
                if (imod(yg/2, 2) == 0) nrscale = randFloat(vec2(xg/2+1,yg-1), SEED);
                else nrscale = randFloat(vec2(xg/2-1,yg-1), SEED);
            }
        }
        else {
            if (xp == 2) nrscale = randFloat(vec2(xg-1,yg/2), SEED);
            else nrscale = randFloat(vec2(xg+1,yg/2), SEED);
        }

        rscale = rscale/2.0+0.5;
        nrscale = nrscale/2.0+0.5;

        float dist = length(local);
        float ndist = length(1.0-local);

        float radius = 1.0 - iTime * rscale * shrinkSpeed;
        float nradius = 1.0 - iTime * nrscale * shrinkSpeed;

        float t = ((uv.y*h)/lineSpeed);
        radius += t*rscale*shrinkSpeed;
        nradius += t*nrscale*shrinkSpeed;

        if (iTime > t) t = (iTime-t)*fadeSpeed;
        else t = 0.0;

        if (xp < 2) {
            if (dist <= radius) color = tintSprite(img, color1, t);
            else if (ndist <= nradius) color = tintSprite(img, color2, t);
        }
        else {
            if (dist <= radius) color = tintSprite(img, color2, t);
            else if (ndist <= nradius) color = tintSprite(img, color1, t);
        }
    }

    gl_FragColor = color;
}