// "Standard" effect: the texture in the brush color. Beat Saber turns alpha into bloom, so _Glow is written there.
Shader "Scribble/Simple"
{
    Properties
    {
        _Tex ("Tex", 2D) = "white" {}
        _Color ("Color", Color) = (0, 0, 0, 0)
        _Cutoff ("Mask Clip Value", Float) = 0.5
        _Glow ("Glow", Float) = 1
        _Tiling ("Tiling", Vector) = (1, 1, 0, 0)
    }

    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" "Queue" = "Geometry" "RenderType" = "TransparentCutout" "IgnoreProjector" = "True" }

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
            CBUFFER_END

            #include "ScribbleStroke.hlsl"

            half4 frag(Varyings input) : SV_Target
            {
                half4 tex = SampleStroke(input.uv * _Tiling.xy, _Cutoff);
                return half4(tex.rgb * _Color.rgb, _Glow);
            }
            ENDHLSL
        }
    }
}
