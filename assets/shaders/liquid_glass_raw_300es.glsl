#version 300 es
precision mediump float;
precision highp int;
uniform highp vec2 uSize;
uniform highp sampler2D uTexture;
uniform highp vec4 uRect;
uniform highp float uRadius;
uniform highp float uDebug;
uniform highp float uBezel;
uniform highp float uRefract;
uniform highp float uMagnify;
uniform highp float uDisp;
uniform highp float uSat;
uniform highp vec4 uTint;
uniform highp float uDark;
uniform highp vec2 uLight;
uniform highp float uDpr;
uniform highp float uRim;
in highp vec2 _fragCoord;
layout(location = 0) out highp vec4 fragColor;
void main()
    highp vec2 _90 = uRect.zw * 0.5;
    highp vec2 _99 = _fragCoord - (uRect.xy + _90);
    highp float _109 = min(uRadius, min(_90.x, _90.y));
    highp vec2 _464 = vec2(_109);
    highp vec2 _465 = (abs(_99) - _90) + _464;
    highp float _477 = (min(max(_465.x, _465.y), 0.0) + length(max(_465, vec2(0.0)))) - _109;
    highp vec2 _483 = uSize - vec2(0.5);
    highp vec2 _486 = clamp(_fragCoord, vec2(0.5), _483) / uSize;
    _486.y = 1.0 - _486.y;
    highp vec4 _493 = texture(uTexture, _486);
    highp vec4 _695 = vec4(0.0);
    if (uDebug > 0.5)
    {
        _695 = vec4(fract(_fragCoord.x * 0.00390625), fract(_fragCoord.y * 0.00390625), (_477 < 0.0) ? 1.0 : 0.20000000298023223876953125, 1.0);
    }
    else
    {
        highp vec4 _696 = vec4(0.0);
        if (_477 <= 1.0)
        {
            highp vec2 _503 = (abs(_99 + vec2(0.75, 0.0)) - _90) + _464;
            highp vec2 _525 = (abs(_99 - vec2(0.75, 0.0)) - _90) + _464;
            highp vec2 _547 = (abs(_99 + vec2(0.0, 0.75)) - _90) + _464;
            highp vec2 _569 = (abs(_99 - vec2(0.0, 0.75)) - _90) + _464;
            highp vec2 _193 = vec2(((min(max(_503.x, _503.y), 0.0) + length(max(_503, vec2(0.0)))) - _109) - ((min(max(_525.x, _525.y), 0.0) + length(max(_525, vec2(0.0)))) - _109), ((min(max(_547.x, _547.y), 0.0) + length(max(_547, vec2(0.0)))) - _109) - ((min(max(_569.x, _569.y), 0.0) + length(max(_569, vec2(0.0)))) - _109));
            highp float _196 = length(_193);
            highp vec2 _693 = vec2(0.0);
            if (_196 > 9.9999997473787516355514526367188e-06)
            {
                _693 = _193 / vec2(_196);
            }
            else
            {
                _693 = vec2(0.0, -1.0);
            }
            highp float _214 = -_477;
            highp float _223 = 1.0 - (clamp(_214, 0.0, uBezel) / max(uBezel, 1.0));
            highp float _231 = 1.0 - sqrt(max(1.0 - (_223 * _223), 0.0));
            highp vec2 _239 = ((-_693) * uRefract) * _231;
            highp vec2 _249 = (_99 / vec2(max(uMagnify, 0.00999999977648258209228515625))) - _99;
            highp float _258 = uDisp * (0.3499999940395355224609375 + (0.64999997615814208984375 * _231));
            highp vec2 _590 = clamp((_fragCoord + _239) + _249, vec2(0.5), _483) / uSize;
            _590.y = 1.0 - _590.y;
            highp vec4 _597 = texture(uTexture, _590);
            highp float _272 = _597.w;
            highp float _283 = _258 * 0.039999999105930328369140625;
            highp vec2 _606 = clamp((_fragCoord + (_239 * (1.0 + _258))) + (_249 * (1.0 + _283)), vec2(0.5), _483) / uSize;
            _606.y = 1.0 - _606.y;
            highp vec2 _622 = clamp((_fragCoord + (_239 * (1.0 - _258))) + (_249 * (1.0 - _283)), vec2(0.5), _483) / uSize;
            _622.y = 1.0 - _622.y;
            highp vec4 _699 = vec4(texture(uTexture, _606).x, _597.y, texture(uTexture, _622).z, _272);
            highp vec3 _311 = _699.xyz;
            highp vec3 _324 = mix(vec3(dot(_311, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875))), _311, vec3(uSat));
            highp vec4 _667 = _699;
            _667.x = _324.x;
            _667.y = _324.y;
            _667.z = _324.z;
            highp vec3 _342 = mix(_667.xyz, uTint.xyz * _272, vec3(uTint.w));
            highp vec4 _674 = _667;
            _674.x = _342.x;
            _674.y = _342.y;
            _674.z = _342.z;
            highp vec3 _367 = _674.xyz + (((vec3(1.0) * pow(_223, 3.0)) * mix(0.100000001490116119384765625, 0.0500000007450580596923828125, uDark)) * _272);
            highp vec4 _681 = _674;
            _681.x = _367.x;
            _681.y = _367.y;
            _681.z = _367.z;
            highp float _378 = dot(_693, uLight);
            highp float _400 = max(_378, 0.0);
            highp vec3 _443 = _681.xyz + ((vec3(1.0) * (uRim * ((((1.0 - smoothstep(0.0, 1.60000002384185791015625 * uDpr, _214)) * ((0.2199999988079071044921875 + (0.7799999713897705078125 * pow(_400, 1.39999997615814208984375))) + (0.4199999868869781494140625 * pow(max(-_378, 0.0), 2.0)))) * mix(0.62000000476837158203125, 0.4000000059604644775390625, uDark)) + (((1.0 - smoothstep(0.0, 5.0 * uDpr, _214)) * pow(_400, 2.0)) * mix(0.1599999964237213134765625, 0.07999999821186065673828125, uDark))))) * _272);
            highp vec4 _688 = _681;
            _688.x = _443.x;
            _688.y = _443.y;
            _688.z = _443.z;
            _696 = _688;
        }
        else
        {
            _696 = _493;
        }
        _695 = _696;
    }
    fragColor = _695;
uTexture
uDebug
uRim
uLight
uSat
uDark
uTint
uDpr
uMagnify
uDisp
uRefract
uBezel
uRadius
uRect
uSize
liquid_glass_fragment_main
