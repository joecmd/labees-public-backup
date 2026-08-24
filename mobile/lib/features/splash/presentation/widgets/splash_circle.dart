import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SplashCircle extends StatelessWidget {
  const SplashCircle({super.key, required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 450.w,
      height: 450.w,
      decoration: BoxDecoration(
        color: color,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(65),
            offset: Offset(0, 4),
            blurRadius: 20,
            spreadRadius: 10,
          ),
        ],
        shape: BoxShape.circle,
      ),
    );
  }
}
