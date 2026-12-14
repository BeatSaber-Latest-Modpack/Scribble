// Buttons, sliders and indicators of the drawing panel.
// _Map is a mask: alpha is the shape, red fades from _Color to _GlowColor, which also glows.
Shader "Scribble/UI"
{
    Properties
    {
        // Set by Unity UI
        [PerRendererData] _MainTex ("Sprite Texture", 2D) = "white" {}
        _Map ("Map", 2D) = "white" {}
        _Color ("Color", Color) = (0, 0, 0, 0)
        _GlowColor ("Glow Color", Color) = (1, 1, 1, 0)
        _Cutoff ("Mask Clip Value", Float) = 0.5
    }

    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" "Queue" = "Geometry" "RenderType" = "TransparentCutout" }

        Pass
        {
            Cull Back

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            TEXTURE2D(_Map); SAMPLER(sampler_Map);

            CBUFFER_START(UnityPerMaterial)
                float4 _Map_ST;
                half4 _Color;
                half4 _GlowColor;
                half _Cutoff;
            CBUFFER_END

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
                output.uv = TRANSFORM_TEX(input.uv, _Map);
                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                half4 map = SAMPLE_TEXTURE2D(_Map, sampler_Map, input.uv);
                clip(map.a - _Cutoff);
                return half4(lerp(_Color.rgb, _GlowColor.rgb, map.r), map.r);
            }
            ENDHLSL
        }
    }
}
