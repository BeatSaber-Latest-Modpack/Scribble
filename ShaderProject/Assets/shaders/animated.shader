// "Animated" effect: like Standard, with the texture moving along the stroke.
Shader "Scribble/AnimatedShader"
{
    Properties
    {
        _Cutoff ("Mask Clip Value", Float) = 0.5
        _Tex ("Tex", 2D) = "white" {}
        _Color ("Color", Color) = (0, 0, 0, 0)
        _Glow ("Glow", Float) = 1
        _Tiling ("Tiling", Vector) = (1, 1, 0, 0)
        _Speed ("Speed", Float) = 1
    }

    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" "Queue" = "Geometry" "RenderType" = "TransparentCutout" }

        Pass
        {
            Cull Off

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            CBUFFER_START(UnityPerMaterial)
                half4 _Color;
                half _Cutoff;
                half _Glow;
                float4 _Tiling;
                float _Speed;
            CBUFFER_END

            #include "ScribbleStroke.hlsl"

            half4 frag(Varyings input) : SV_Target
            {
                // The texture repeats, so only the fraction matters. It keeps the UVs precise after hours of playing
                float2 uv = input.uv * _Tiling.xy + float2(frac(_Speed * _Time.y), 0);
                half4 tex = SampleStroke(uv, _Cutoff);
                return half4(tex.rgb * _Color.rgb, _Glow);
            }
            ENDHLSL
        }
    }
}
