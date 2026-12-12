#version 460 core

// 液态玻璃 · 原版算法 1:1 移植
// 来源：com.cungen.cungen 的 Impeller 产物内嵌 GLSL（已提取原件存档）
// 适配：Flutter runtime effect 入口（FlutterFragCoord / 无 in 声明）

#include <flutter/runtime_effect.glsl>

precision mediump float;
precision highp int;

uniform vec2      uSize;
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
uniform sampler2D uTexture;

out vec4 fragColor;

float sdRB(vec2 p, vec2 b, float r) {
    vec2 d = abs(p) - b + vec2(r);
    return min(max(d.x, d.y), 0.0) + length(max(d, vec2(0.0))) - r;
}

void main() {
    vec2 fragCoord = FlutterFragCoord().xy;

    vec2  halfB = uRect.zw * 0.5;
    vec2  p     = fragCoord - (uRect.xy + halfB);
    float r     = min(uRadius, min(halfB.x, halfB.y));
    float sdf   = sdRB(p, halfB, r);

    vec2 texMax = uSize - vec2(0.5);
    vec2 uv     = clamp(fragCoord, vec2(0.5), texMax) / uSize;
    uv.y = 1.0 - uv.y;
    vec4 raw = texture(uTexture, uv);

    vec4 result;

    if (uDebug > 0.5) {
        result = vec4(fract(fragCoord.x * 0.00390625),
                      fract(fragCoord.y * 0.00390625),
                      (sdf < 0.0) ? 1.0 : 0.2, 1.0);
    } else if (sdf <= 1.0) {
        // ── 1. SDF 梯度求法线（±0.75px 四点差分） ──
        float dx = sdRB(p + vec2(0.75, 0.0), halfB, r)
                 - sdRB(p - vec2(0.75, 0.0), halfB, r);
        float dy = sdRB(p + vec2(0.0, 0.75), halfB, r)
                 - sdRB(p - vec2(0.0, 0.75), halfB, r);
        vec2  g  = vec2(dx, dy);
        float gl = length(g);
        vec2  n  = (gl > 1e-5) ? (g / gl) : vec2(0.0, -1.0);

        // ── 2. bezel 弧面剖面 ──
        float dEdge  = -sdf;
        float tBezel = 1.0 - clamp(dEdge, 0.0, uBezel) / max(uBezel, 1.0);
        float arc    = 1.0 - sqrt(max(1.0 - tBezel * tBezel, 0.0));

        // ── 3. 折射 / 放大 / 色散 ──
        vec2  refrOff = (-n) * uRefract * arc;
        vec2  magOff  = (p / max(uMagnify, 0.01)) - p;
        float dispAmt = uDisp * (0.35 + 0.65 * arc);
        float dispMag = dispAmt * 0.04;

        vec2 uvC = clamp(fragCoord + refrOff + magOff, vec2(0.5), texMax) / uSize;
        uvC.y = 1.0 - uvC.y;
        vec4 cC = texture(uTexture, uvC);

        vec2 uvR = clamp(fragCoord + refrOff * (1.0 + dispAmt) + magOff * (1.0 + dispMag),
                         vec2(0.5), texMax) / uSize;
        uvR.y = 1.0 - uvR.y;
        vec2 uvB = clamp(fragCoord + refrOff * (1.0 - dispAmt) + magOff * (1.0 - dispMag),
                         vec2(0.5), texMax) / uSize;
        uvB.y = 1.0 - uvB.y;

        // ── 4. 三通道分离采样（色散） ──
        float aa = cC.a;
        vec4  chr = vec4(texture(uTexture, uvR).x, cC.y, texture(uTexture, uvB).z, aa);

        // ── 5. 饱和度 ──
        vec3 luma = vec3(dot(chr.xyz, vec3(0.2126, 0.7152, 0.0722)));
        vec3 sat  = mix(luma, chr.xyz, vec3(uSat));

        // ── 6. tint 混合 ──
        vec3 tinted = mix(sat, uTint.xyz * aa, vec3(uTint.w));

        // ── 7. 内缘提亮 pow(bezel,3) ──
        vec3 inner = tinted + vec3(1.0) * pow(tBezel, 3.0) * mix(0.10, 0.05, uDark) * aa;

        // ── 8. 边缘光：窄 1.6dp 高光 + 宽 5dp 柔光 ──
        float ndl   = dot(n, uLight);
        float front = max(ndl, 0.0);
        float rimN  = (1.0 - smoothstep(0.0, 1.6 * uDpr, dEdge))
                    * ((0.22 + 0.78 * pow(front, 1.4)) + 0.42 * pow(max(-ndl, 0.0), 2.0));
        float rimW  = (1.0 - smoothstep(0.0, 5.0 * uDpr, dEdge)) * pow(front, 2.0);

        vec3 rim = inner + vec3(1.0) * (uRim * (rimN * mix(0.62, 0.40, uDark)
                        + rimW * mix(0.16, 0.08, uDark))) * aa;

        result = vec4(rim, aa);
    } else {
        result = raw;
    }

    fragColor = result;
}