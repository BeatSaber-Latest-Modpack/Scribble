// "Lit" effect: a metallic surface lit by Beat Saber's own directional lights and reflection probe, which fades into its fog.
// Brushes set these properties with CustomEffectProperties.
Shader "Custom/TubeLit"
{
    Properties
    {
        _Color ("Color", Color) = (0.3, 0.3, 0.3, 1)
        _Metallic ("Metallic", Range(0, 1)) = 0.888
        _Smoothness ("Smoothness", Range(0, 1)) = 0.8
        // Keeps the color visible where there is no light, like in the menu
        _Ambient ("Ambient", Range(0, 1)) = 0.25

        [Space]
        _ReflectionProbeIntensity ("Reflection Probe Intensity", Float) = 1
        _ReflectionProbeBoxProjectionSizeOffset ("Box Projection Size Offset", Vector) = (20, 0, 0, 0)
        _ReflectionProbeBoxProjectionPositionOffset ("Box Projection Position Offset", Vector) = (0, 0, 0, 0)

        [Space]
        _FogStartOffset ("Fog Start Offset", Float) = 0
        _FogScale ("Fog Scale", Float) = 0.01
        _FogHeightScale ("Fog Height Scale", Float) = 1
        _FogHeightOffset ("Fog Height Offset", Float) = 0

        [Space]
        [Enum(UnityEngine.Rendering.CullMode)] _Cull ("Cull", Float) = 2
        [Enum(Off, 0, On, 1)] _ZWrite ("Z Write", Float) = 1
        _StencilRefValue ("Stencil Ref Value", Float) = 0
        [Enum(UnityEngine.Rendering.CompareFunction)] _StencilComp ("Stencil Comp", Float) = 8
        [Enum(UnityEngine.Rendering.StencilOp)] _StencilPass ("Stencil Pass", Float) = 0
        [Enum(UnityEngine.Rendering.BlendMode)] _BlendSrcFactor ("Blend Src Factor", Float) = 1
        [Enum(UnityEngine.Rendering.BlendMode)] _BlendDstFactor ("Blend Dst Factor", Float) = 0
        [Enum(UnityEngine.Rendering.BlendMode)] _BlendSrcFactorA ("Blend Src Factor A", Float) = 0
        [Enum(UnityEngine.Rendering.BlendMode)] _BlendDstFactorA ("Blend Dst Factor A", Float) = 0
    }

    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" "Queue" = "Geometry" "RenderType" = "Opaque" }

        Pass
        {
            Cull [_Cull]
            ZWrite [_ZWrite]
            Blend [_BlendSrcFactor] [_BlendDstFactor], [_BlendSrcFactorA] [_BlendDstFactorA]
            Stencil
            {
                Ref [_StencilRefValue]
                Comp [_StencilComp]
                Pass [_StencilPass]
            }

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            CBUFFER_START(UnityPerMaterial)
                float4 _Color;
                float _Metallic;
                float _Smoothness;
                float _Ambient;
                float _ReflectionProbeIntensity;
                float3 _ReflectionProbeBoxProjectionSizeOffset;
                float3 _ReflectionProbeBoxProjectionPositionOffset;
                float _FogStartOffset;
                float _FogScale;
                float _FogHeightScale;
                float _FogHeightOffset;
                float _Cull;
                float _ZWrite;
                float _StencilRefValue;
                float _StencilComp;
                float _StencilPass;
                float _BlendSrcFactor;
                float _BlendDstFactor;
                float _BlendSrcFactorA;
                float _BlendDstFactorA;
            CBUFFER_END

            // Everything below is set by the game
            #define DIRECTIONAL_LIGHTS 5
            float4 _DirectionalLightDirections[DIRECTIONAL_LIGHTS];
            float4 _DirectionalLightColors[DIRECTIONAL_LIGHTS];

            // Each channel of the two reflection probes is the light of one light id
            TEXTURECUBE(_ReflectionProbeTexture1); SAMPLER(sampler_ReflectionProbeTexture1);
            TEXTURECUBE(_ReflectionProbeTexture2); SAMPLER(sampler_ReflectionProbeTexture2);
            float4 _LightProbeLightBakeIdA;
            float4 _LightProbeLightBakeIdB;
            float4 _LightProbeLightBakeIdC;
            float4 _LightProbeLightBakeIdD;
            float4 _LightProbeLightBakeIdE;
            float4 _LightProbeLightBakeIdF;
            float3 _ReflectionProbePosition;
            float3 _ReflectionProbeBoundsMin;
            float3 _ReflectionProbeBoundsMax;

            TEXTURE2D(_BloomPrePassTexture); SAMPLER(sampler_BloomPrePassTexture);
            float2 _CustomFogTextureToScreenRatio;
            float4 _StereoCameraEyeOffsets; // left x, right x, left y, right y

            TEXTURE2D(_GlobalBlueNoiseTex); SAMPLER(sampler_GlobalBlueNoiseTex);
            float4 _GlobalBlueNoiseParams;
            float _GlobalRandomValue;

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                float4 tangentOS : TANGENT;
                float2 uv : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float3 positionWS : TEXCOORD0;
                float3 normalWS : TEXCOORD1;
                float3 fogUV : TEXCOORD2;
                float3 noiseUV : TEXCOORD3;
                float3 acrossWS : TEXCOORD4;
                float across : TEXCOORD5;
                UNITY_VERTEX_OUTPUT_STEREO
            };

            Varyings vert(Attributes input)
            {
                Varyings output;
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

                output.positionWS = TransformObjectToWorld(input.positionOS.xyz);
                output.normalWS = TransformObjectToWorldNormal(input.normalOS);
                output.acrossWS = cross(output.normalWS, TransformObjectToWorldDir(input.tangentOS.xyz));
                output.across = input.uv.y * 2 - 1;
                output.positionCS = TransformWorldToHClip(output.positionWS);

                float w = output.positionCS.w;
                float2 eyeOffset = unity_StereoEyeIndex == 0 ? _StereoCameraEyeOffsets.xz : _StereoCameraEyeOffsets.yw;
                float2 screenPos = float2(output.positionCS.x, output.positionCS.y * _ProjectionParams.x) * 0.5 + 0.5 * w;
                screenPos += eyeOffset * w;

                output.fogUV = float3((screenPos - 0.5 * w) * _CustomFogTextureToScreenRatio + 0.5 * w, w);
                output.noiseUV = float3(screenPos * _GlobalBlueNoiseParams.xy + w * _GlobalRandomValue + UNITY_MATRIX_M._m03_m13, w);
                return output;
            }

            float3 DecodeProbeChannel(float value, float4 bakeId)
            {
                // The upper half of the range is the bright center of the light
                float highlight = max(value - 0.5, 0) * bakeId.w;
                return min(value, 0.5) * bakeId.rgb + highlight * highlight;
            }

            float3 SampleReflection(float3 positionWS, float3 direction)
            {
                // Box projection
                float3 boundsMin = _ReflectionProbeBoundsMin - _ReflectionProbeBoxProjectionSizeOffset;
                float3 boundsMax = _ReflectionProbeBoundsMax + _ReflectionProbeBoxProjectionSizeOffset;
                float3 distances = ((direction > 0 ? boundsMax : boundsMin) - positionWS) / direction;
                float hitDistance = min(min(distances.x, distances.y), distances.z);
                direction = direction * hitDistance + positionWS - (_ReflectionProbePosition + _ReflectionProbeBoxProjectionPositionOffset);

                float roughness = 1 - _Smoothness;
                float mip = roughness * (1.7 - 0.7 * roughness) * 6;
                float3 probe1 = SAMPLE_TEXTURECUBE_LOD(_ReflectionProbeTexture1, sampler_ReflectionProbeTexture1, direction, mip).rgb;
                float3 probe2 = SAMPLE_TEXTURECUBE_LOD(_ReflectionProbeTexture2, sampler_ReflectionProbeTexture2, direction, mip).rgb;

                return DecodeProbeChannel(probe1.r, _LightProbeLightBakeIdA)
                     + DecodeProbeChannel(probe1.g, _LightProbeLightBakeIdB)
                     + DecodeProbeChannel(probe1.b, _LightProbeLightBakeIdC)
                     + DecodeProbeChannel(probe2.r, _LightProbeLightBakeIdD)
                     + DecodeProbeChannel(probe2.g, _LightProbeLightBakeIdE)
                     + DecodeProbeChannel(probe2.b, _LightProbeLightBakeIdF);
            }

            float4 frag(Varyings input) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);

                // Lines are flat, this shades them like a tube
                float across = clamp(input.across, -0.95, 0.95);
                float3 normal = SafeNormalize(input.normalWS * sqrt(1 - across * across) + input.acrossWS * across);
                float3 view = input.positionWS - GetCameraPositionWS();
                float distanceSquared = dot(view, view);
                view /= sqrt(distanceSquared);

                float3 specular = saturate(2 * SampleReflection(input.positionWS, reflect(view, normal)));
                specular *= _ReflectionProbeIntensity * lerp(1, _Color.rgb, _Metallic);
                specular *= 2 * _Smoothness * (0.2 + 0.8 * _Metallic);

                float3 diffuse = 0;
                for (int i = 0; i < DIRECTIONAL_LIGHTS; i++)
                    diffuse += max(dot(normal, _DirectionalLightDirections[i].xyz), 0) * _DirectionalLightColors[i].rgb;

                // Darker towards the edges, so the shape is visible without lights
                float facing = saturate(dot(normal, -view));
                float ambient = _Ambient * lerp(0.2, 1, facing * facing);

                float3 color = (diffuse * (1 - _Metallic) + ambient) * _Color.rgb + specular;

                // ACES tonemapping
                color = saturate(color * (2.51 * color + 0.03) / (color * (2.43 * color + 0.59) + 0.14));

                float distanceFog = 1 - 1 / (1 + max(max(distanceSquared - _FogStartOffset, 0) * _FogScale, 0));
                float heightFog = 1 - smoothstep(0, 1, input.positionWS.y * _FogHeightScale + _FogHeightOffset);
                float3 fogColor = SAMPLE_TEXTURE2D(_BloomPrePassTexture, sampler_BloomPrePassTexture, input.fogUV.xy / input.fogUV.z).rgb;
                color = lerp(color, fogColor, max(distanceFog, heightFog));

                // Dithering against banding
                color += (SAMPLE_TEXTURE2D(_GlobalBlueNoiseTex, sampler_GlobalBlueNoiseTex, input.noiseUV.xy / input.noiseUV.z).r - 0.5) / 255;
                return float4(color, 0);
            }
            ENDHLSL
        }
    }
}
