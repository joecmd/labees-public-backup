import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_state.dart';

class PhotoUploadBox extends StatelessWidget {
  const PhotoUploadBox({
    super.key,
    required this.title,
    required this.subtitle,
    this.onImagePicked,
    this.isUploading = false,
    this.uploadedFiles = const [],
    this.pendingFile,
    this.maxFiles = 5,
  });

  final String title;
  final String subtitle;

  /// Called with the picked [File] so screens can trigger cubit method.
  final void Function(File file)? onImagePicked;
  final bool isUploading;

  /// Already-uploaded files to display as thumbnails (network URLs).
  final List<UploadedFile> uploadedFiles;

  /// A locally-picked file not yet uploaded to the server.
  final File? pendingFile;
  final int maxFiles;

  bool get _hasPendingFile => pendingFile != null;
  bool get _hasAnyFiles => uploadedFiles.isNotEmpty || _hasPendingFile;
  bool get _canAddMore =>
      !_hasPendingFile && uploadedFiles.length < maxFiles && !isUploading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_hasAnyFiles) ...[
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              if (_hasPendingFile)
                SizedBox(
                  width: 72.w,
                  height: 72.h,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(pendingFile!, fit: BoxFit.cover),
                  ),
                ),
              for (final f in uploadedFiles)
                SizedBox(
                  width: 72.w,
                  height: 72.h,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      f.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppColors.offWhiteColor,
                        child: const Icon(Icons.image_not_supported),
                      ),
                    ),
                  ),
                ),
              if (_canAddMore)
                _AddMoreButton(onPressed: _pickImage),
            ],
          ),
          Gap(8.h),
          Text(
            '${uploadedFiles.length + (_hasPendingFile ? 1 : 0)}/$maxFiles photos',
            style: TextStyles.cairo16GreyBlueRegular,
          ),
        ] else
          CustomPaint(
            painter: _DashedBorderPainter(),
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 26.w, vertical: 40.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyles.cairo18DarkBlueBold,
                      textAlign: TextAlign.center,
                    ),
                    Gap(16.h),
                    Text(
                      subtitle,
                      style: TextStyles.cairo16DarkBlueRegular,
                      textAlign: TextAlign.center,
                    ),
                    Gap(16.h),
                    Center(
                      child: isUploading
                          ? const CircularProgressIndicator(
                              color: AppColors.mainDarkBlueColor,
                            )
                          : SizedBox(
                              width: 84.w,
                              height: 40.h,
                              child: AppTextButton(
                                text: context.tr(LocaleKeys.help_center_upload_btn),
                                backgroundColor: AppColors.offWhiteColor,
                                textStyle: TextStyles.cairo15DarkBlueSemiBold,
                                borderRadius: 20,
                                buttonMinSize: const Size(0, 0),
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                onPressed: _pickImage,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (isUploading && uploadedFiles.isNotEmpty) ...[
          Gap(8.h),
          Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
              const SizedBox(width: 8),
              Text(context.tr(LocaleKeys.help_center_uploading)),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null && onImagePicked != null) {
      onImagePicked!(File(picked.path));
    }
  }
}

class _AddMoreButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _AddMoreButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 72.w,
        height: 72.h,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.offWhiteColor),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.add_photo_alternate_outlined),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.offWhiteColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const dashWidth = 8.0;
    const dashSpace = 4.0;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
          const Radius.circular(12),
        ),
      );

    for (final pathMetric in path.computeMetrics()) {
      double distance = 0;
      while (distance < pathMetric.length) {
        canvas.drawPath(
          pathMetric.extractPath(distance, distance + dashWidth),
          paint,
        );
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => false;
}
