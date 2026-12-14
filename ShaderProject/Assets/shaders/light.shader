// "Light1" to "Light6" effects: the brightness follows one of the lights the game bakes its environments with.
// (Almost) black strokes take the color of the light instead of their own.
Shader "Unlit/Light"
{
    Properties
    {
        _Tex ("Texture", 2D) = "white" {}
        _Color ("Color", Color) = (1, 1, 1, 1)
        _Cutoff ("Mask Clip Value", Float) = 0.5
        _Glow ("Glow", Range(0, 1)) = 1
        _Tiling ("Tiling", Vector) = (1, 1, 0, 0)
        _Id ("Id", Range(0, 5)) = 0
        // When the color is coming from the light
        _GlowMultiplier1 ("Glow Multiplier 1", Range(0, 10)) = 1
        // When using the brush color
        _GlowMultiplier2 ("Glow Multiplier 2", Range(0, 10)) = 1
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
                float _Id;
                half _GlowMultiplier1;
                half _GlowMultiplier2;
            CBUFFER_END

            // Set by the game
            float4 _LightmapLightBakeIdA;
            float4 _LightmapLightBakeIdB;
            float4 _LightmapLightBakeIdC;
            float4 _LightmapLightBakeIdD;
            float4 _LightmapLightBakeIdE;
            float4 _LightmapLightBakeIdF;

            // Set by the plugin: how many of the lights the current environment has
            float _ScribbleLightCount;

            #include "ScribbleStroke.hlsl"

            float3 GetLight()
            {
                // Environments without this light use another one, otherwise the effect would do nothing in them
                int id = round(_Id);
                int count = round(_ScribbleLightCount);
                if (count > 0) id = (uint)id % (uint)count;
                if (id == 0) return _LightmapLightBakeIdA.rgb;
                if (id == 1) return _LightmapLightBakeIdB.rgb;
                if (id == 2) return _LightmapLightBakeIdC.rgb;
                if (id == 3) return _LightmapLightBakeIdD.rgb;
                if (id == 4) return _LightmapLightBakeIdE.rgb;
                return _LightmapLightBakeIdF.rgb;
            }

            float4 frag(Varyings input) : SV_Target
            {
                SampleStroke(input.uv * _Tiling.xy, _Cutoff);

                float3 light = GetLight();
                float brightness = Max3(light.r, light.g, light.b);

                // 0.1 in sRGB, the color space colors are picked in
                if (Max3(_Color.r, _Color.g, _Color.b) < 0.01)
                    return float4(light, brightness * _Glow) * _GlowMultiplier1;

                // Unlit strokes keep their own color without the glow, otherwise they would be black
                brightness *= _GlowMultiplier2;
                return float4((1 + brightness) * _Color.rgb, brightness * _Glow);
            }
            ENDHLSL
        }
    }
}
