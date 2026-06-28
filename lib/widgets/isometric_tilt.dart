import 'package:flutter/material.dart';
import '../theme/app_curves.dart';

/// Wraps [child] in a 3D perspective transform that rotates on the Y‑axis.
///
/// Designed for the featured carousel where each page looks tilted away
/// from the viewer. [tiltAngle] controls the max Y‑axis rotation in
/// radians (default ~8°). Set to `0` to drive tilt externally via
/// [externalTilt].
class IsometricTilt extends StatefulWidget {
  final Widget child;
  final double tiltAngle;
  final double? externalTilt;

  const IsometricTilt({
    super.key,
    required this.child,
    this.tiltAngle = 0.14,
    this.externalTilt,
  });

  @override
  State<IsometricTilt> createState() => _IsometricTiltState();
}

class _IsometricTiltState extends State<IsometricTilt>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  double _targetTilt = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AppCurves.durationNormal,
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: AppCurves.premiumSpring);
    _ctrl.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(IsometricTilt old) {
    super.didUpdateWidget(old);
    if (widget.externalTilt != null) {
      final newTarget = widget.externalTilt!;
      if ((newTarget - _targetTilt).abs() > 0.001) {
        _targetTilt = newTarget;
        _ctrl
          ..value = (_ctrl.value * 2).clamp(0.0, 1.0)
          ..forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tilt = widget.externalTilt ?? _anim.value * widget.tiltAngle;

    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0008)
        ..rotateY(tilt)
        ..rotateX(-tilt * 0.3),
      child: widget.child,
    );
  }
}
