Shader "Unlit/WaterFixed"
{
    Properties
    {
        _NoiseTex ("NoiseTex", 2D) = "white" {}
        _BumpTex("BumpTex", 2D) = "white" {}
        _DeepColor("DeepColor", Color) = (0, 0, 0, 0)
        _ShallowColor("ShallowColor", Color) = (0, 0, 0, 0)
        _RampDistance("RampDistance", float) = 0
        _Scale("TexScale", Vector) = (0, 0, 0, 0)
        _NoiseCutOff("NoiseCutOff", float) = 0
        _FoamThickness("FoamThickness", float) = 0
        _FoamColor("foamColor", Color) = (0, 0, 0, 0)
        _Distortion("distortion", float) = 0
        _SimulationTex("SimulationTex", 2D) = "white" {}
        _RippleStrength("RippleStrength", float) = 1
        _DebugRipple("Debug Ripple (1=on)", float) = 0
    }

    SubShader
    {
        Tags { "RenderType"="Opaque" "Queue" = "Transparent" }
        ZWrite Off
        Blend SrcAlpha OneMinusSrcAlpha
        LOD 100

        GrabPass{"_GrabTexture"}

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float4 vertex : SV_POSITION;
                float2 meshUV : TEXCOORD0;       // Ë®²¨
                float4 screenPos : TEXCOORD1;    // ÕÛÉä
                float3 worldPos : TEXCOORD2;     // ÅÝÄ­
            };

            sampler2D _NoiseTex, _BumpTex, _GrabTexture, _SimulationTex, _CameraDepthTexture;
            float4 _DeepColor, _ShallowColor, _Scale, _FoamColor;
            float _RampDistance, _NoiseCutOff, _FoamThickness, _Distortion, _DebugRipple, _RippleStrength;

            v2f vert(appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.screenPos = ComputeScreenPos(o.vertex);
                o.meshUV = v.uv;
                o.worldPos = mul(unity_ObjectToWorld, v.vertex).xyz;
                return o;
            }

            fixed4 BlendColor(fixed4 top, fixed4 bottom)
            {
                float3 col = top.rgb * top.a + bottom.rgb * (1 - top.a);
                float a = top.a + bottom.a * (1 - top.a);
                return fixed4(col, a);
            }

            fixed4 frag(v2f i) : SV_Target
            {
                fixed4 noise = tex2D(_NoiseTex, float2(i.worldPos.x * _Scale.x, i.worldPos.z) + _Time.x)
                             + tex2D(_NoiseTex, float2(i.worldPos.x, i.worldPos.z * _Scale.y) + _Time.x);
                float ripple = tex2D(_SimulationTex, i.meshUV).x; // Ë®²¨Æ«ÒÆ
                float2 rippleOffset = ripple * _RippleStrength;

                float2 screenUV = i.screenPos.xy / i.screenPos.w;
                float depth = LinearEyeDepth(tex2D(_CameraDepthTexture, screenUV));
                float waterDepthDiff = saturate((depth - i.screenPos.w) / _RampDistance);

                float foamDepthDiff = saturate((depth - i.screenPos.w) / _FoamThickness) + _NoiseCutOff;
                float foam = noise > foamDepthDiff ? 1 : 0;
                float2 foamUV = i.worldPos.xz + rippleOffset * 0.1;
                fixed4 foamColor = foam * tex2D(_NoiseTex, foamUV) * _FoamColor;

                fixed3 bump = UnpackNormal(tex2D(_BumpTex, i.worldPos.xz + _Time.x));
                float2 offset = bump.xy * _Distortion + rippleOffset;

                float4 screenPos = float4(i.screenPos.xy + offset, i.screenPos.zw);
                float2 uv = screenPos.xy / screenPos.w;
                depth = LinearEyeDepth(tex2D(_CameraDepthTexture, uv));
                waterDepthDiff = saturate((depth - i.screenPos.w) / _RampDistance);

                if (_DebugRipple > 0.5)
                {
                    return fixed4(ripple, ripple, ripple, 1);
                }

                float2 grabUV = screenUV + rippleOffset;
                fixed4 refrColor = tex2D(_GrabTexture, grabUV);

                fixed4 waterColor = lerp(_ShallowColor, _DeepColor, waterDepthDiff);
                waterColor = BlendColor(waterColor, refrColor);

                return BlendColor(foamColor, waterColor);
            }

            ENDCG
        }
    }
}
