import 'package:flutter/material.dart';

class TransitionBuilders {
  static Widget fadeTransitionBuilder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final fadeAnimation = Tween(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: animation, curve: Interval(0, 0.3)));
    return FadeTransition(opacity: fadeAnimation, child: child);
  }
}
