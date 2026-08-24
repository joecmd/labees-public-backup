import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';

/// Confirms the one action that creates an external ShipBee job.
Future<bool> showReadyForDeliveryConfirmation(BuildContext context) async {
  return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            'orders.ready_for_delivery'.tr(),
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontWeight: FontWeight.bold,
              color: AppColors.mainDarkBlueColor,
            ),
          ),
          content: Text(
            'orders.ready_for_delivery_confirm'.tr(),
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              color: AppColors.mainDarkBlueColor,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text('common.no'.tr()),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text('common.yes'.tr()),
            ),
          ],
        ),
      ) ??
      false;
}
