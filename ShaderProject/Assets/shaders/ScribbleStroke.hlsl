// Vertex stage and texture sampling shared by the stroke shaders.
// A shader defines its material properties in UnityPerMaterial (with _Tiling) before including this file.
#ifndef SCRIBBLE_STROKE_INCLUDED
#define SCRIBBLE_STROKE_INCLUDED

TEXTURE2D(_Tex); SAMPLER(sampler_Tex);

struct Attributes
{
    float4 positionOS : POSITION;
    float2 uv : TEXCOORD0;
    UNITY_VERTEX_INPUT_INSTANCE_ID
};

struct Varyings
{
    float4 positionCS : SV_POSITION;
    float2 uv : TEXCOORD0;
    UNITY_VERTEX_OUTPUT_STEREO
};

Varyings vert(Attributes input)
{
    Varyings output;
    UNITY_SETUP_INSTANCE_ID(input);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);
    output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
    output.uv = input.uv;
    return output;
}

half4 SampleStroke(float2 uv, half cutoff)
{
    half4 tex = SAMPLE_TEXTURE2D(_Tex, sampler_Tex, uv);
    clip(tex.a - cutoff);
    return tex;
}

#endif
