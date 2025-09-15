Shader "Unlit/WaterWave"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
    }
    SubShader
    {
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
                float2 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            float _WaveStrength;
            float _WaveSpeed;
            float _WaveLength;
            float _WaveStrengthFallFactor;
            //不断延伸的半径距离，在离这个距离的_WaveWidth内才能产生水波
            float _CurWaveDistance[10];
            float _WaveWidth;
            float4 _WaveStartPoses[10];
            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                UNITY_TRANSFER_FOG(o,o.vertex);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                for (int j = 0; j < 10; j++) {
                    //鼠标点击的地方为中心点
                    fixed2 center = fixed2(_WaveStartPoses[j].x, _WaveStartPoses[j].y);
                    fixed2 offset = i.uv - center;
                    //保持水波形状为圆
                    offset *= float2(_ScreenParams.x / _ScreenParams.y, 1);
                    //uv点与中心点的距离
                    float dist = sqrt(offset.x * offset.x + offset.y * offset.y);
                    //圆心往外的方向
                    fixed2 offsetDir = normalize(offset);
                    //在_CurWaveDistance的_WaveWidth距离内才会产生效果，Step(a,x),x<a返回0，x >= a 返回1
                    float _CurWaveWidth = _WaveWidth * (1 + dist);
                    float discardFactor = step(abs(dist - _CurWaveDistance[j]), _CurWaveWidth);
                    //以距离为函数扭曲屏幕,时间控制波往后传播，dist决定波形，实现的是不断往外波动的水波
                    fixed2 offsetFactor = sin(_Time.y * _WaveSpeed + dist * _WaveLength);
                    //水波从里到外波长不变振幅以1/r衰减
                    float _CurWaveStrength = _WaveStrength * (1 / dist * _WaveStrengthFallFactor);
                    i.uv = i.uv + _CurWaveStrength * offsetDir * offsetFactor * discardFactor;
                }
                return tex2D(_MainTex, i.uv);
            }
            ENDCG
        }
    }
}
