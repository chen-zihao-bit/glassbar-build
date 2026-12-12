import 'dart:math' as math;

/// Spring1D — 还原自快照 cungen/ui/widgets/spring.dart
/// 半隐式欧拉积分，参数: 刚度/阻尼/质量
class Spring1D {
  Spring1D({required this.x, this.stiffness = 420, this.damping = 26, this.mass = 1});
  double x;
  double v = 0;
  final double stiffness, damping, mass;

  /// 返回 true 表示已收敛，可停帧
  bool step(double dt, double target) {
    const maxDt = 1 / 120.0;
    var rem = dt;
    while (rem > 0) {
      final h = math.min(maxDt, rem);
      final f = -stiffness * (x - target) - damping * v;
      v += f / mass * h;
      x += v * h;
      rem -= h;
    }
    return (x - target).abs() < 0.4 && v.abs() < 6.0;
  }
}
