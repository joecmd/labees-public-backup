import 'package:cross_file/cross_file.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_dropdown_field.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/features/categories/data/models/category_model.dart';

// Max product images a vendor can attach (was effectively 4 in the old UI).
const int kMaxProductImages = 8;

// ─────────────────────── Upload Card ───────────────────────

class AddProductUploadCard extends StatefulWidget {
  const AddProductUploadCard({
    super.key,
    required this.imageUrls,
    this.pendingFiles = const [],
    this.onPickImages,
    this.onRemoveUploaded,
    this.onRemovePending,
    this.maxImages = kMaxProductImages,
  });

  /// Already-persisted image urls (edit mode) shown as network images.
  final List<String> imageUrls;

  /// Locally-picked images not yet uploaded; previewed via their web-blob path
  /// and uploaded only when the product is saved.
  final List<XFile> pendingFiles;
  final VoidCallback? onPickImages;

  /// Remove an already-uploaded image (by url) / a pending pick (by index).
  final void Function(String url)? onRemoveUploaded;
  final void Function(int index)? onRemovePending;

  /// Maximum total images (persisted + pending) allowed.
  final int maxImages;

  @override
  State<AddProductUploadCard> createState() => _AddProductUploadCardState();
}

class AddProductSizeGuideCard extends StatelessWidget {
  const AddProductSizeGuideCard({
    super.key,
    required this.url,
    required this.pendingFile,
    required this.onPick,
    required this.onRemove,
  });

  final String? url;
  final XFile? pendingFile;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final displayName =
        pendingFile?.name ??
        (url == null || url!.isEmpty
            ? null
            : Uri.tryParse(url!)?.pathSegments.last);
    return _BasePanel(
      title: 'add_product.size_guide'.tr(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'add_product.size_guide_hint'.tr(),
            style: TextStyles.cairo12greyBlueRegular,
          ),
          Gap(12.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  displayName ?? 'add_product.size_guide_upload'.tr(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.cairo14DarkBlueRegular,
                ),
              ),
              Gap(8.w),
              IconButton(
                tooltip: 'add_product.size_guide_upload'.tr(),
                onPressed: onPick,
                icon: const Icon(Icons.upload_file),
                color: AppColors.mainDarkBlueColor,
              ),
              if (displayName != null)
                IconButton(
                  tooltip: 'add_product.size_guide_remove'.tr(),
                  onPressed: onRemove,
                  icon: const Icon(Icons.close),
                  color: AppColors.redColor,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddProductUploadCardState extends State<AddProductUploadCard> {
  // The path currently shown in the big preview. For a persisted image this is
  // its url; for a pending pick it's the blob path. Null = default (first
  // persisted, else first pending). Tapping a thumbnail sets this.
  String? _selectedPreviewPath;

  // All previewable paths in display order (persisted urls first, then pending
  // blob paths) — used to validate/reset the selection when the lists change.
  List<String> get _allPaths => [
    ...widget.imageUrls,
    ...widget.pendingFiles.map((f) => f.path),
  ];

  @override
  void didUpdateWidget(AddProductUploadCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Drop a stale selection if the selected image was removed.
    if (_selectedPreviewPath != null &&
        !_allPaths.contains(_selectedPreviewPath)) {
      _selectedPreviewPath = null;
    }
  }

  // The path to render in the big preview: the explicit selection, else the
  // first persisted, else the first pending, else null (placeholder).
  String? get _mainPreviewPath {
    if (_selectedPreviewPath != null &&
        _allPaths.contains(_selectedPreviewPath)) {
      return _selectedPreviewPath;
    }
    return _allPaths.isNotEmpty ? _allPaths.first : null;
  }

  @override
  Widget build(BuildContext context) {
    final mainPath = _mainPreviewPath;
    return _BasePanel(
      title: 'Upload Image',
      child: Column(
        children: [
          // Main image — the tapped thumbnail, else first available, else placeholder.
          // Both persisted (network) and pending (web-blob) paths load via
          // Image.network on web.
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: AspectRatio(
              aspectRatio: 1,
              child: mainPath != null
                  ? Image.network(
                      mainPath,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => _placeholder(),
                    )
                  : _placeholder(),
            ),
          ),

          Gap(12.h),

          // Show ALL images (persisted + pending) as thumbnails, wrapping onto
          // new lines so more than a few don't overflow. Up to maxImages total.
          Wrap(
            spacing: 8.w,
            runSpacing: 8.w,
            children: [
              // Persisted thumbnails (network) then pending picks (local blob),
              // each tappable (sets the main preview) with a remove (X) badge.
              ...widget.imageUrls.map(
                (url) => _thumb(
                  Image.network(
                    url,
                    width: 60.r,
                    height: 60.r,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) =>
                        _buildThumbnailFallback(),
                  ),
                  onTap: () => setState(() => _selectedPreviewPath = url),
                  selected: mainPath == url,
                  onRemove: widget.onRemoveUploaded == null
                      ? null
                      : () => widget.onRemoveUploaded!(url),
                ),
              ),
              ...widget.pendingFiles.asMap().entries.map(
                (e) => _thumb(
                  Image.network(
                    e.value.path,
                    width: 60.r,
                    height: 60.r,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) =>
                        _buildThumbnailFallback(),
                  ),
                  onTap: () =>
                      setState(() => _selectedPreviewPath = e.value.path),
                  selected: mainPath == e.value.path,
                  onRemove: widget.onRemovePending == null
                      ? null
                      : () => widget.onRemovePending!(e.key),
                ),
              ),
              // Add-more button, hidden once the max is reached.
              if (widget.imageUrls.length + widget.pendingFiles.length <
                  widget.maxImages)
                GestureDetector(
                  onTap: widget.onPickImages,
                  child: Container(
                    width: 60.r,
                    height: 60.r,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: AppColors.mainDarkBlueColor,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.add,
                      size: 24.sp,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // Tappable thumbnail: taps the body to set the main preview, with a top-right
  // remove (X) badge when a remove callback exists. A [selected] thumbnail gets
  // a highlight border so the vendor sees which one is the big preview.
  Widget _thumb(
    Widget image, {
    VoidCallback? onTap,
    bool selected = false,
    VoidCallback? onRemove,
  }) {
    final clipped = GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: selected ? AppColors.mainDarkBlueColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6.r),
          child: image,
        ),
      ),
    );
    if (onRemove == null) return clipped;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        clipped,
        Positioned(
          top: -6.r,
          right: -6.r,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 20.r,
              height: 20.r,
              decoration: const BoxDecoration(
                color: AppColors.redColor,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.close, size: 13.sp, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _placeholder() => Container(
    width: double.infinity,
    color: const Color(0xFFF1F5F9),
    child: Icon(Icons.image_outlined, size: 64.sp, color: AppColors.greyColor),
  );

  Widget _buildThumbnailFallback() => Container(
    width: 60.r,
    height: 60.r,
    color: AppColors.offWhiteColor,
    child: Icon(Icons.checkroom, size: 28.sp, color: AppColors.greyColor),
  );
}

// ─────────────────────── Collection Card ───────────────────────

class AddProductCollectionCard extends StatelessWidget {
  const AddProductCollectionCard({
    super.key,
    required this.collections,
    required this.onChanged,
    this.isLoading = false,
    this.selectedCollectionId,
    this.validator,
  });

  final List<CategoryModel> collections;
  final ValueChanged<String?> onChanged;
  final bool isLoading;
  final String? selectedCollectionId;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return _BasePanel(
      title: 'Collection',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Choose Collection', style: TextStyles.cairo14greyBlueRegular),
          Gap(8.h),
          if (isLoading)
            const Center(
              child: CircularProgressIndicator(
                color: AppColors.mainDarkBlueColor,
              ),
            )
          else
            AppDropdownField<String>(
              hintText: 'Select department (Women, Men or Kids)',
              value: selectedCollectionId,
              isClearable: true,
              width: double.infinity,
              validator: validator,
              onChanged: onChanged,
              items: collections
                  .map(
                    (c) => DropdownMenuItem(
                      value: c.id,
                      child: Text(c.content ?? c.slug),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────── Category Card ───────────────────────

class AddProductCategoryCard extends StatelessWidget {
  const AddProductCategoryCard({
    super.key,
    required this.subcategories,
    required this.onChanged,
    this.isLoading = false,
    this.selectedCategoryId,
    this.validator,
  });

  final List<CategoryModel> subcategories;
  final ValueChanged<String?> onChanged;
  final bool isLoading;
  final String? selectedCategoryId;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return _BasePanel(
      title: 'Category',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Exact product category',
            style: TextStyles.cairo14greyBlueRegular,
          ),
          Gap(8.h),
          if (isLoading)
            const Center(
              child: CircularProgressIndicator(
                color: AppColors.mainDarkBlueColor,
              ),
            )
          else
            AppDropdownField<String>(
              hintText: subcategories.isEmpty
                  ? 'Select a collection first'
                  : 'Select exact category before publishing',
              value: selectedCategoryId,
              isClearable: true,
              width: double.infinity,
              validator: validator,
              onChanged: onChanged,
              items: subcategories
                  .map(
                    (c) => DropdownMenuItem(
                      value: c.id,
                      child: Text(c.content ?? c.slug),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────── Tags Card ───────────────────────

class AddProductTagsCard extends StatelessWidget {
  const AddProductTagsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return _BasePanel(
      title: 'Tags',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Product Tags', style: TextStyles.cairo14greyBlueRegular),
          Gap(8.h),
          _buildTextField(hintText: "Enter tags"),
        ],
      ),
    );
  }

  Widget _buildTextField({required String hintText}) {
    return AppTextFormField(
      hintText: hintText,
      validator: (_) => null,
      inputStyle: TextStyles.cairo14DarkBlueRegular,
      hintStyle: TextStyles.cairo14greyBlueRegular,
      fillColor: AppColors.whiteColor,
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15.r),
        borderSide: const BorderSide(color: Colors.transparent),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15.r),
        borderSide: const BorderSide(color: Colors.transparent),
      ),
    );
  }
}

// ─────────────────────── Base Panel ───────────────────────

class _BasePanel extends StatelessWidget {
  final String title;
  final Widget child;

  const _BasePanel({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(30.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyles.cairo20DarkBlueBold),
          Gap(16.h),
          child,
        ],
      ),
    );
  }
}
