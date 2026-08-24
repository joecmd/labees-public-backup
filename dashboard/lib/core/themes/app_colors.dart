import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class AppColors {
  static const Color mainDarkBlueColor = Color(0xFF263141);
  static const Color blackColor = Color(0xFF393E46);
  static const Color greyColor = Color(0xFF70757A);
  static const Color tealColor = Color(0xFF00ADB5);
  static const Color greyBlueColor = Color(0xFF597298);
  static const Color blueColor = Color(0xFF2C10FF);
  static const Color redColor = Color(0xFFFF0000);
  static const Color heavyOffWhiteColor = Color(0xFFE5DBDB);
  static const Color offWhiteColor = Color(0xFFEFEFEF);
  static const Color whiteColor = Color(0xFFF5F7FA);

  // Status badge colors
  static const Color pendingBadgeBg = Color(0xFFFEF3C7);
  static const Color pendingBadgeText = Color(0xFFA15929);
  static const Color approvedBadgeBg = Color(0xFFDCFCE7);
  static const Color approvedBadgeText = Color(0xFF267142);
  static const Color rejectedBadgeBg = Color(0xFFFEE2E2);
  static const Color rejectedBadgeText = Color(0xFFA53232);
  static const Color processingBadgeBg = Color(0xFFE8F2ED);
  static const Color shippedBadgeBg = Color(0xFFDBEAFE);
  static const Color shippedBadgeText = Color(0xFF0000A5);
  static const Color sidebarBg = Color(0xFFFFFFFF);
  static const Color sidebarActiveItemBg = Color(0xFFEFEFEF);

  /// Brand text-selection highlight tint (teal @ ~30% alpha). Replaces the
  /// default Material violet/pink selection. Cursor and selection handles
  /// reuse the opaque [tealColor] (FR-001).
  static const Color textSelectionColor = Color(0x4D00ADB5);
}
