// "DotBPM" effect: a glowing dot runs along the stroke once per beat.
// _ScribbleBeat is a global set by the plugin: the current beat of the song, or seconds in the menu.
Shader "Scribble/DotBPM"
{
    Properties
    {
        _Cutoff ("Mask Clip Value", Float) = 0.5
        _Tex ("Tex", 2D) = "white" {}
        _Color ("Color", Color) = (0, 0, 0, 0)
        _Color2 ("Color2", Color) = (0, 0, 0, 0)
        _Tiling ("Tiling", Vector) = (1, 1, 0, 0)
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
                half4 _Color2;
                half _Cutoff;
                float4 _Tiling;
            CBUFFER_END

            float _ScribbleBeat;

            #include "ScribbleStroke.hlsl"

            half4 frag(Varyings input) : SV_Target
            {
                half4 tex = SampleStroke(input.uv * _Tiling.xy, _Cutoff);
                // Goes a bit past the end (1.1), so the dot leaves the stroke before it starts again
                float position = frac(_ScribbleBeat) * 1.1 - 0.04;
                half isDot = step(abs(input.uv.x - position), 0.07);
                return half4(tex.rgb * lerp(_Color.rgb, _Color2.rgb, isDot), isDot);
            }
            ENDHLSL
        }
    }
}
