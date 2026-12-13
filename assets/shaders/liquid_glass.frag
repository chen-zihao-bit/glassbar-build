#version 460 core
// ═══════════════════════════════════════════════════════════════
// 液态玻璃 fragment shader · 逐行等价于原版 SPIR-V
//
// 真值来源：com.cungen.cungen 的 assets/shaders/liquid_glass.frag
//          26,792 B SPIR-V 二进制，内含 #version 300 es 原文
//          反编译的可读版存档 liquid_glass_raw_300es.glsl (5,263 B)
//
// 相对原件的改动只有三处，全部是平台适配，算法一字未动：
//   1. #version 300 es -> 460 core（Flutter runtime effect 要求）
//   2. 去掉 precision / highp 限定符（ES 专有，460 core 不接受）
//   3. 入口：in vec2 _fragCoord -> FlutterFragCoord().xy
//
// 原件变量编号保留在注释里，便于逐行对照：
//   _90 halfB   _99 p      _109 r    _464 rv    _477 sdf
//   _483 texMax _486 uvRaw  _493 raw  _193 g     _196 gl
//   _693 n      _214 depth  _223 bez  _231 arc   _239 refrOff
//   _249 magOff _258 dispAmt _283 dispMag  _597 cc  _272 alpha
//   _606 uvR    _622 uvB    _699 chr  _324 sat   _342 tinted
//   _367 lit    _378 ndl    _400 ndlP _443 rimmed
// ═══════════════════════════════════════════════════════════════
#include <flutter/runtime_effect.glsl>

// 声明顺序严格对齐原件。uTexture 不占 float slot。
uniform vec2      uSize;
uniform sampler2D uTexture;
uniform vec4      uRect;
uniform float     uRadius;
uniform float     uDebug;
uniform float     uBezel;
uniform float     uRefract;
uniform float     uMagnify;
uniform float     uDisp;
uniform float     uSat;
uniform vec4      uTint;
uniform float     uDark;
uniform vec2      uLight;
uniform float     uDpr;
uniform float     uRim;

out vec4 fragColor;

float sdRBox(vec2 d, vec2 halfB, float r) {
    vec2 q = (abs(d) - halfB) + vec2(r);
    return (min(max(q.x, q.y), 0.0) + length(max(q, vec2(0.0)))) - r;
}

void main() {
    vec2 fc = FlutterFragCoord().xy;

    vec2  halfB = uRect.zw * 0.5;
    vec2  p     = fc - (uRect.xy + halfB);
    float r     = min(uRadius, min(halfB.x, halfB.y));
    vec2  rv    = vec2(r);

    vec2  q   = (abs(p) - halfB) + rv;
    float sdf = (min(max(q.x, q.y), 0.0) + length(max(q, vec2(0.0)))) - r;

    vec2 texMax = uSize - vec2(0.5);
    vec2 uvRaw  = clamp(fc, vec2(0.5), texMax) / uSize;
    uvRaw.y = 1.0 - uvRaw.y;
    vec4 raw = texture(uTexture, uvRaw);

    vec4 col = vec4(0.0);

    if (uDebug > 0.5) {
        col = vec4(fract(fc.x * 0.00390625),
                   fract(fc.y * 0.00390625),
                   (sdf < 0.0) ? 1.0 : 0.2,
                   1.0);
    } else {
        vec4 inner = vec4(0.0);

        if (sdf <= 1.0) {
            // ── 1. 四点差分求法线（±0.75 像素）──
            vec2 px0 = (abs(p + vec2(0.75, 0.0)) - halfB) + rv;
            vec2 px1 = (abs(p - vec2(0.75, 0.0)) - halfB) + rv;
            vec2 py0 = (abs(p + vec2(0.0, 0.75)) - halfB) + rv;
            vec2 py1 = (abs(p - vec2(0.0, 0.75)) - halfB) + rv;

            float dx0 = (min(max(px0.x, px0.y), 0.0) + length(max(px0, vec2(0.0)))) - r;
            float dx1 = (min(max(px1.x, px1.y), 0.0) + length(max(px1, vec2(0.0)))) - r;
            float dy0 = (min(max(py0.x, py0.y), 0.0) + length(max(py0, vec2(0.0)))) - r;
            float dy1 = (min(max(py1.x, py1.y), 0.0) + length(max(py1, vec2(0.0)))) - r;

            vec2  g  = vec2(dx0 - dx1, dy0 - dy1);
            float gl = length(g);
            vec2  n;
            if (gl > 9.9999997473787516355514526367188e-06) {
                n = g / vec2(gl);
            } else {
                n = vec2(0.0, -1.0);
            }

            // ── 2. bezel 弧面剖面 ──
            float depth = -sdf;
            float bez   = 1.0 - (clamp(depth, 0.0, uBezel) / max(uBezel, 1.0));
            float arc   = 1.0 - sqrt(max(1.0 - (bez * bez), 0.0));

            // ── 3. 折射 + 放大偏移 ──
            vec2 refrOff = ((-n) * uRefract) * arc;
            vec2 magOff  = (p / vec2(max(uMagnify, 0.00999999977648258209228515625))) - p;

            // ── 4. 色散量 ──
            float dispAmt = uDisp * (0.3499999940395355224609375
                                   + (0.64999997615814208984375 * arc));

            vec2 uvC = clamp((fc + refrOff) + magOff, vec2(0.5), texMax) / uSize;
            uvC.y = 1.0 - uvC.y;
            vec4  cc    = texture(uTexture, uvC);
            float alpha = cc.w;

            float dispMag = dispAmt * 0.039999999105930328369140625;

            vec2 uvR = clamp((fc + (refrOff * (1.0 + dispAmt)))
                                + (magOff * (1.0 + dispMag)),
                             vec2(0.5), texMax) / uSize;
            uvR.y = 1.0 - uvR.y;

            vec2 uvB = clamp((fc + (refrOff * (1.0 - dispAmt)))
                                + (magOff * (1.0 - dispMag)),
                             vec2(0.5), texMax) / uSize;
            uvB.y = 1.0 - uvB.y;

            vec4 chr = vec4(texture(uTexture, uvR).x,
                            cc.y,
                            texture(uTexture, uvB).z,
                            alpha);

            // ── 5. 饱和度 ──
            vec3 rgb = chr.xyz;
            vec3 sat = mix(vec3(dot(rgb, vec3(0.2125999927520751953125,
                                              0.715200006961822509765625,
                                              0.072200000286102294921875))),
                           rgb, vec3(uSat));

            // ── 6. tint ──
            vec3 tinted = mix(sat, uTint.xyz * alpha, vec3(uTint.w));

            // ── 7. 内缘提亮 ──
            vec3 lit = tinted
                + (((vec3(1.0) * pow(bez, 3.0))
                    * mix(0.100000001490116119384765625,
                          0.0500000007450580596923828125, uDark)) * alpha);

            // ── 8. 双层边缘光 ──
            float ndl  = dot(n, uLight);
            float ndlP = max(ndl, 0.0);

            float rimNear = (1.0 - smoothstep(0.0, 1.60000002384185791015625 * uDpr, depth))
                * ((0.2199999988079071044921875
                    + (0.7799999713897705078125 * pow(ndlP, 1.39999997615814208984375)))
                   + (0.4199999868869781494140625 * pow(max(-ndl, 0.0), 2.0)))
                * mix(0.62000000476837158203125, 0.4000000059604644775390625, uDark);

            float rimFar = (1.0 - smoothstep(0.0, 5.0 * uDpr, depth))
                * pow(ndlP, 2.0)
                * mix(0.1599999964237213134765625, 0.07999999821186065673828125, uDark);

            vec3 rimmed = lit + ((vec3(1.0) * (uRim * (rimNear + rimFar))) * alpha);

            inner = vec4(rimmed, alpha);
        } else {
            inner = raw;
        }

        col = inner;
    }

    fragColor = col;
}