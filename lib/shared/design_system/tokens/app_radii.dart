import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Bo góc chuẩn của design system.
@immutable
class AppRadii extends ThemeExtension<AppRadii> {
  const new({
    this.sm = 4,
    this.md = 8,
    this.lg = 16,
    this.xl = 28,
    this.pill = 999,
  });

  static const regular = AppRadii();

  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double pill;

  BorderRadius get smAll => BorderRadius.circular(sm);
  BorderRadius get mdAll => BorderRadius.circular(md);
  BorderRadius get lgAll => BorderRadius.circular(lg);
  BorderRadius get xlAll => BorderRadius.circular(xl);
  BorderRadius get pillAll => BorderRadius.circular(pill);

  @override
  AppRadii copyWith({
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? pill,
  }) {
    return AppRadii(
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      pill: pill ?? this.pill,
    );
  }

  @override
  AppRadii lerp(AppRadii? other, double t) {
    if (other == null) return this;
    return AppRadii(
      sm: lerpDouble(sm, other.sm, t)!,
      md: lerpDouble(md, other.md, t)!,
      lg: lerpDouble(lg, other.lg, t)!,
      xl: lerpDouble(xl, other.xl, t)!,
      pill: lerpDouble(pill, other.pill, t)!,
    );
  }
}
