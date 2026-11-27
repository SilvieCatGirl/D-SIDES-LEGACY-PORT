#pragma header
uniform float uTime;

const int EFFECT_TYPE_DREAMY = 0;
const int EFFECT_TYPE_WAVY = 1;
const int EFFECT_TYPE_HEAT_WAVE_HORIZONTAL = 2;
const int EFFECT_TYPE_HEAT_WAVE_VERTICAL = 3;
const int EFFECT_TYPE_FLAG = 4;

uniform int effectType;
uniform float uSpeed;
uniform float uFrequency;
uniform float uWaveAmplitude;

// modified version of the WiggleEffect shader in base nightmarevision
// i jsut dont like that it stretches the images ok. i just wanted it to loop back around ok.
void main()
{
    #pragma body

    vec2 pt = openfl_TextureCoordv;
    float x = 0.0;
    float y = 0.0;

    if (effectType == EFFECT_TYPE_DREAMY)
    {
        float offsetX = sin(pt.y * uFrequency + uTime * uSpeed) * uWaveAmplitude;
        pt.x += offsetX;
    }
    else if (effectType == EFFECT_TYPE_WAVY)
    {
        float offsetY = sin(pt.x * uFrequency + uTime * uSpeed) * uWaveAmplitude;
        pt.y += offsetY;
    }
    else if (effectType == EFFECT_TYPE_HEAT_WAVE_HORIZONTAL)
    {
        x = sin(pt.x * uFrequency + uTime * uSpeed) * uWaveAmplitude;
    }
    else if (effectType == EFFECT_TYPE_HEAT_WAVE_VERTICAL)
    {
        y = sin(pt.y * uFrequency + uTime * uSpeed) * uWaveAmplitude;
    }
    else if (effectType == EFFECT_TYPE_FLAG)
    {
        y = sin(pt.y * uFrequency + 10.0 * pt.x + uTime * uSpeed) * uWaveAmplitude;
        x = sin(pt.x * uFrequency + 5.0 * pt.y + uTime * uSpeed) * uWaveAmplitude;
    }

    vec2 uv = fract(pt + vec2(x, y));
    gl_FragColor = texture2D(bitmap, uv);
}