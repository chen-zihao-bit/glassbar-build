#version 460 core
// ═══════════════════════════════════════════════════════════════
// 液态玻璃 fragment shader · 逐行等价于原版 SPIR-V
//
// 真值来源：com.cungen.cungen 的 assets/shaders/liquid_glass.frag
//          26,792 B SPIR-V 二进制，内部含 #version 300 es 原文
//          反编译出的可读版存档在 liquid_glass_raw_300es.glsl (5,263 B)
//
// 本文件相对原件的**唯一改动**是入口：
//   原件：  in highp vec2 _fragCoord;   void main()
//   本文件：FlutterFragCoord().xy        void main() {
// 算法、常量、运算顺序一字未动。
//
// 原件变量名映射（保留原编号，方便对照）：
//   _90  halfB      _99  p         _109 r         _464 rv
//   _477 sdf        _483 texMax    _486 uvRaw     _493 raw
//   _193 g          _196 gl        _693 n         _214 depth
//   _223 bez        _231 arc       _239 refrOff   _249 magOff
//   _258 dispAmt    _283 dispMag   _597 cc        _272 alpha
//   _606 uvR        _622 uvB       _699 chr       _324 sat
//   _342 tinted     _367 lit       _378 ndl       _400 ndlP
//   _443 rimmed
// ═══════════════════════════════════════════════════════════════
#include <flutter/runtime_effect.glsl>

precision mediump float;
precision highp int;

// 声明顺序严格对齐原件（uTexture 在第二位，但它不占用 float slot）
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

// 圆角矩形有符号距离场（原件内联展开，这里提成函数，数学完全相同）
float sdRBox(vec2 d, vec2 halfB, float r) {
    vec2 q = (abs(d) - halfB) + vec2(r);
    return (min(max(q.x, q.y), 0.0) + length(max(q, vec2(0.0)))) - r;
}

void main() {
    highp vec2 fc = FlutterFragCoord().xy;

    highp vec2  halfB = uRect.zw * 0.5;              // _90
    highp vec2  p     = fc - (uRect.xy + halfB);     // _99
    highp float r     = min(uRadius, min(halfB.x, halfB.y)); // _109
    highp vec2  rv    = vec2(r);                     // _464

    highp vec2  q     = (abs(p) - halfB) + rv;       // _465
    highp float sdf   = (min(max(q.x, q.y), 0.0) + length(max(q, vec2(0.0)))) - r; // _477

    highp vec2  texMax = uSize - vec2(0.5);          // _483
    highp vec2  uvRaw  = clamp(fc, vec2(0.5), texMax) / uSize; // _486
    uvRaw.y = 1.0 - uvRaw.y;
    highp vec4  raw    = texture(uTexture, uvRaw);   // _493

    highp vec4 col = vec4(0.0);                      // _695

    if (uDebug > 0.5) {
        col = vec4(fract(fc.x * 0.00390625),
                   fract(fc.y * 0.00390625),
                   (sdf < 0.0) ? 1.0 : 0.2,
                   1.0);
    } else {
        highp vec4 inner = vec4(0.0);                // _696

        if (sdf <= 1.0) {
            // ── 1. SDF 四点差分求法线（±0.75 px）──
            highp vec2 px0 = (abs(p + vec2(0.75, 0.0)) - halfB) + rv; // _503
            highp vec2 px1 = (abs(p - vec2(0.75, 0.0)) - halfB) + rv; // _525
            highp vec2 py0 = (abs(p + vec2(0.0, 0.75)) - halfB) + rv; // _547
            highp vec2 py1 = (abs(p - vec2(0.0, 0.75)) - halfB) + rv; // _569

            highp float dx0 = (min(max(px0.x, px0.y), 0.0) + length(max(px0, vec2(0.0)))) - r;
            highp float dx1 = (min(max(px1.x, px1.y), 0.0) + length(max(px1, vec2(0.0)))) - r;
            highp float dy0 = (min(max(py0.x, py0.y), 0.0) + length(max(py0, vec2(0.0)))) - r;
            highp float dy1 = (min(max(py1.x, py1.y), 0.0) + length(max(py1, vec2(0.0)))) - r;

            highp vec2  g  = vec2(dx0 - dx1, dy0 - dy1);   // _193
            highp float gl = length(g);                    // _196
            highp vec2  n;                                 // _693
            if (gl > 9.9999997473787516355514526367188e-06) {
                n = g / vec2(gl);
            } else {
                n = vec2(0.0, -1.0);
            }

            // ── 2. bezel 弧面剖面 ──
            highp float depth = -sdf;                      // _214
            highp float bez   = 1.0 - (clamp(depth, 0.0, uBezel) / max(uBezel, 1.0)); // _223
            highp float arc   = 1.0 - sqrt(max(1.0 - (bez * bez), 0.0));               // _231

            // ── 3. 折射偏移 ──
            highp vec2 refrOff = ((-n) * uRefract) * arc;                              // _239
            // ── 4. 放大偏移 ──
            highp vec2 magOff  = (p / vec2(max(uMagnify, 0.00999999977648258209228515625))) - p; // _249
            // ── 5. 色散量 ──
            highp float dispAmt = uDisp * (0.3499999940395355224609375
                                         + (0.64999997615814208984375 * arc));          // _258

            // 中心采样
            highp vec2 uvC = clamp((fc + refrOff) + magOff, vec2(0.5), texMax) / uSize; // _590
            uvC.y = 1.0 - uvC.y;
            highp vec4  cc    = texture(uTexture, uvC);                                 // _597
            highp float alpha = cc.w;                                                   // _272

            highp float dispMag = dispAmt * 0.039999999105930328369140625;              // _283

            // R 通道（向外）
            highp vec2 uvR = clamp((fc + (refrOff * (1.0 + dispAmt)))
                                      + (magOff * (1.0 + dispMag)),
                                   vec2(0.5), texMax) / uSize;                          // _606
            uvR.y = 1.0 - uvR.y;
            // B 通道（向内）
            highp vec2 uvB = clamp((fc + (refrOff * (1.0 - dispAmt)))
                                      + (magOff * (1.0 - dispMag)),
                                   vec2(0.5), texMax) / uSize;                          // _622
            uvB.y = 1.0 - uvB.y;

            highp vec4 chr = vec4(texture(uTexture, uvR).x,
                                  cc.y,
                                  texture(uTexture, uvB).z,
                                  alpha);                                               // _699

            // ── 6. 饱和度 ──
            highp vec3 rgb = chr.xyz;
            highp vec3 sat = mix(vec3(dot(rgb, vec3(0.2125999927520751953125,
                                                   0.715200006961822509765625,
                                                   0.072200000286102294921875))),
                                 rgb, vec3(uSat));                                      // _324

            // ── 7. tint 混合 ──
            highp vec3 tinted = mix(sat, uTint.xyz * alpha, vec3(uTint.w));              // _342

            // ── 8. 内缘提亮（bezel 三次方）──
            highp vec3 lit = tinted
                + (((vec3(1.0) * pow(bez, 3.0))
                    * mix(0.100000001490116119384765625,
                          0.0500000007450580596923828125, uDark)) * alpha);             // _367

            // ── 9. 双层边缘光 ──
            highp float ndl  = dot(n, uLight);                                          // _378
            highp float ndlP = max(ndl, 0.0);                                           // _400

            highp float rimNear = (1.0 - smoothstep(0.0, 1.60000002384185791015625 * uDpr, depth))
                * ((0.2199999988079071044921875
                    + (0.7799999713897705078125 * pow(ndlP, 1.39999997615814208984375)))
                   + (0.4199999868869781494140625 * pow(max(-ndl, 0.0), 2.0)))
                * mix(0.62000000476837158203125, 0.4000000059604644775390625, uDark);

            highp float rimFar = (1.0 - smoothstep(0.0, 5.0 * uDpr, depth))
                * pow(ndlP, 2.0)
                * mix(0.1599999964237213134765625, 0.07999999821186065673828125, uDark);

            highp vec3 rimmed = lit + ((vec3(1.0) * (uRim * (rimNear + rimFar))) * alpha); // _443

            inner = vec4(rimmed, alpha);                                                // _688
        } else {
            inner = raw;
        }

        col = inner;
    }

    fragColor = col;
}