import 'package:flutter/material.dart';
import 'package:labees/core/themes/styles.dart';

class CenteredEmptyState extends StatelessWidget {
  const CenteredEmptyState({
    super.key,
    required this.message,
    this.padding = EdgeInsets.zero,
  });

  final String message;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyles.cairo16GreyBlueRegular,
        ),
      ),
    );
  }
}
