Shader "Sprites/Indie2D/PixelOutlineHitFlash"
{
    Properties
    {
        [PerRendererData] _MainTex ("Sprite Texture", 2D) = "white" {}
        _Color ("Tint", Color) = (1,1,1,1)
        _OutlineColor ("Outline Color", Color) = (0.08,0.05,0.16,1)
        _OutlineWidth ("Outline Width", Range(0,4)) = 1
        _HitFlash ("Hit Flash", Range(0,1)) = 0
        _FlashColor ("Flash Color", Color) = (1,1,1,1)
    }
    SubShader
    {
        Tags { "Queue"="Transparent" "IgnoreProjector"="True" "RenderType"="Transparent" "CanUseSpriteAtlas"="True" }
        Cull Off Lighting Off ZWrite Off Blend SrcAlpha OneMinusSrcAlpha
        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"

            struct appdata { float4 vertex : POSITION; float4 color : COLOR; float2 uv : TEXCOORD0; };
            struct v2f { float4 vertex : SV_POSITION; fixed4 color : COLOR; float2 uv : TEXCOORD0; };

            sampler2D _MainTex;
            float4 _MainTex_TexelSize;
            fixed4 _Color;
            fixed4 _OutlineColor, _FlashColor;
            float _OutlineWidth, _HitFlash;
            fixed4 frag(v2f i) : SV_Target
            {
                fixed4 tex = tex2D(_MainTex, i.uv) * i.color;
                float2 px = _MainTex_TexelSize.xy * _OutlineWidth;
                float a = max(max(tex2D(_MainTex, i.uv + float2(px.x, 0)).a, tex2D(_MainTex, i.uv - float2(px.x, 0)).a),
                              max(tex2D(_MainTex, i.uv + float2(0, px.y)).a, tex2D(_MainTex, i.uv - float2(0, px.y)).a));
                fixed4 col = tex;
                if (tex.a < 0.1 && a > 0.5) col = _OutlineColor;
                else if (tex.a >= 0.1) col.rgb = lerp(col.rgb, _FlashColor.rgb, _HitFlash);
                return col;
            }
            v2f vert(appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                o.color = v.color * _Color;
                return o;
            }
            ENDCG
        }
    }
}
