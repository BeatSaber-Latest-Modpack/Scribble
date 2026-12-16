// The ring that shows the brush size and color at the tip of the saber. It always faces the camera.
Shader "Unlit/sh_brush"
{
    Properties
    {
        _Color ("Color", Color) = (1, 1, 1, 1)
        _SecondaryColor ("Secondary Color", Color) = (1, 1, 1, 1)
        // Red: rotating part, in the secondary color. Green: static part, in the main color
        _MainTex ("Texture", 2D) = "white" {}
        _RotationSpeed ("Rotation Speed", Float) = 2
        _Clip ("Clip", Range(0, 1)) = 0.5
    }

    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" "Queue" = "Geometry" "RenderType" = "TransparentCutout" }

        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            TEXTURE2D(_MainTex); SAMPLER(sampler_MainTex);

            CBUFFER_START(UnityPerMaterial)
                half4 _Color;
                half4 _SecondaryColor;
                float4 _MainTex_ST;
                float _RotationSpeed;
                half _Clip;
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
                // Billboard: rotate and scale in view space around the position of the object
                float3 centerVS = TransformWorldToView(TransformObjectToWorld(float3(0, 0, 0)));
                output.positionCS = TransformWViewToHClip(centerVS + mul((float3x3)UNITY_MATRIX_M, input.positionOS.xyz));
                output.uv = input.uv * _MainTex_ST.xy + _MainTex_ST.zw;
                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                float s, c;
                sincos(_RotationSpeed * _Time.y, s, c);
                float2 rotatedUV = mul(input.uv - 0.5, float2x2(c, s, -s, c)) + 0.5;

                half rotating = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, rotatedUV).r;
                half fixedPart = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv).g;
                clip(max(rotating, fixedPart) - _Clip);
                return lerp(_SecondaryColor, _Color, step(0.3, fixedPart));
            }
            ENDHLSL
        }
    }
}
