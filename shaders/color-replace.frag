#pragma header

uniform vec4 uReplaceColor; // RGBA 0..1
uniform vec4 uReplaceBorder; // RGBA 0..1

// Two thresholds for a smooth transition:
// - uBlackMin: below this = treated as black (keep original)
// - uBlackMax: above this = treated as non-black (replace)

uniform float uBlackMin;
uniform float uBlackMax;
uniform float uAlpha;

void main()
{
    vec4 tex = flixel_texture2D(bitmap, openfl_TextureCoordv);

    // Keep transparency
    if (tex.a <= 0.0)
    {
        gl_FragColor = tex;
        return;
    }

    // "brightness" of pixel (how far from black it is)
    float brightness = max(tex.r, max(tex.g, tex.b));

    float t = smoothstep(uBlackMin, uBlackMax, brightness);

    vec4 borderColor = vec4(uReplaceBorder.rgb, tex.a * uReplaceBorder.a);
    vec4 fillColor   = vec4(uReplaceColor.rgb, tex.a * uReplaceColor.a);

    vec4 finalColor = mix(borderColor, fillColor, t);

    gl_FragColor = finalColor * uAlpha;
}