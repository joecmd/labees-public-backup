import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:labees_dashboard/core/helpers/app_dialogs.dart';
import 'package:labees_dashboard/core/helpers/app_regex.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/products/presentation/cubits/products_cubit.dart';
import 'package:labees_dashboard/features/products/presentation/cubits/products_state.dart';
import 'package:labees_dashboard/features/products/presentation/screens/manage_products_screen.dart';
import 'package:labees_dashboard/features/products/presentation/widgets/add_product_general_info_card.dart';
import 'package:labees_dashboard/features/products/presentation/widgets/add_product_left_panels.dart';
import 'package:labees_dashboard/features/products/presentation/widgets/add_product_right_panels.dart';

class AddEditProductScreen extends StatelessWidget {
  const AddEditProductScreen({super.key, this.productId, this.managedBrandId});

  final String? productId;
  final String? managedBrandId;

  bool get isEditMode => productId != null;

  static const String routePath = '/vendor/add-product';
  static const String editRoutePath = '/vendor/edit-product';

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProductsCubit>(
      create: (_) {
        final cubit = GetIt.instance<ProductsCubit>();
        if (managedBrandId != null) cubit.manageBrand(managedBrandId!);
        return cubit;
      },
      child: _AddEditProductView(
        productId: productId,
        managedBrandId: managedBrandId,
      ),
    );
  }
}

class _AddEditProductView extends StatefulWidget {
  const _AddEditProductView({this.productId, this.managedBrandId});

  final String? productId;
  final String? managedBrandId;

  @override
  State<_AddEditProductView> createState() => _AddEditProductViewState();
}

class _AddEditProductViewState extends State<_AddEditProductView> {
  bool get isEditMode => widget.productId != null;

  // Owns the product form; widget calls validate() before invoking the cubit.
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  /// Locally-picked images, previewed immediately but only uploaded on save.
  List<XFile> _pendingImages = [];

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ProductsCubit>();
    cubit.loadCollections();
    cubit.loadLabels();
    if (isEditMode) {
      cubit.loadProductDetail(widget.productId!);
    }
  }

  // FR-020: pick one or more images and preview them locally. The actual upload
  // is deferred to save (ProductsCubit.saveProduct) so abandoned picks never
  // orphan a file on the backend. Capped at kMaxProductImages total.
  Future<void> _onPickImages() async {
    final picked = await _imagePicker.pickMultiImage();
    if (picked.isEmpty) return;
    if (!mounted) return;
    final remaining = kMaxProductImages - _pendingImages.length;
    if (remaining <= 0) {
      _showMaxImagesMessage();
      return;
    }
    final toAdd = picked.take(remaining).toList();
    setState(() => _pendingImages = [..._pendingImages, ...toAdd]);
    if (picked.length > remaining) _showMaxImagesMessage();
  }

  Future<void> _onPickSizeGuide() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'pdf'],
      withData: true,
    );
    final file = result?.files.singleOrNull;
    if (file == null || !mounted) return;
    context.read<ProductsCubit>().setPendingSizeGuide(file.xFile);
  }

  void _showMaxImagesMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('You can add up to $kMaxProductImages images.')),
    );
  }

  void _onRemovePendingImage(int index) {
    if (index < 0 || index >= _pendingImages.length) return;
    setState(() {
      final next = [..._pendingImages];
      next.removeAt(index);
      _pendingImages = next;
    });
  }

  void _onSavePressed() {
    // Block save on invalid input (FR-026); cubit re-validates as a safety net.
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<ProductsCubit>().saveProduct(
      productId: widget.productId,
      pendingImages: _pendingImages,
    );
    // Staged picks are cleared only on saveSuccess (see the listener) — keeping
    // them on failure preserves the preview and lets the user retry the save.
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();

    return BlocListener<ProductsCubit, ProductsState>(
      listenWhen: (_, curr) =>
          curr is ProductsSaveSuccess ||
          curr is ProductsSaveError ||
          curr is ProductsDeleteSuccess ||
          curr is ProductsAiAutofillSuccess ||
          curr is ProductsAiAutofillError,
      listener: (context, state) {
        state.whenOrNull(
          // Autofill fills the controllers inside the cubit; just confirm.
          aiAutofillSuccess: () => AppNotifications.showSuccess(
            context,
            'AI filled the product details — review and edit as needed',
          ),
          aiAutofillError: (message) =>
              AppNotifications.showError(context, message),
          saveSuccess: () {
            // The picks are now persisted on the product — safe to drop them.
            setState(() => _pendingImages = []);
            AppNotifications.showSuccess(
              context,
              'add_product.save_success'.tr(),
            );
            // Go to the listing rather than pop — this screen is entered via
            // context.go (which replaces the stack), so there's nothing to pop
            // (GoError). Matches the delete-success navigation below.
            if (widget.managedBrandId != null) {
              context.pop();
            } else {
              context.go(ManageProductsScreen.routePath);
            }
          },
          saveError: (message) => AppNotifications.showError(context, message),
          deleteSuccess: () {
            AppNotifications.showSuccess(
              context,
              'add_product.delete_success'.tr(),
            );
            // Return to the products listing rather than popping — the deleted
            // product no longer exists, so the previous route may be stale.
            if (widget.managedBrandId != null) {
              context.pop();
            } else {
              context.go(ManageProductsScreen.routePath);
            }
          },
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.whiteColor,
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────────────
              Row(
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.grid_view_rounded,
                        size: 28.sp,
                        color: AppColors.mainDarkBlueColor,
                      ),
                      Gap(10.w),
                      Text(
                        isEditMode ? 'Edit Product' : 'Add New Product',
                        style: TextStyle(
                          fontFamily: FontFamilyHelper.cairo,
                          fontSize: 28.sp,
                          fontWeight: FontWeightHelper.bold,
                          color: AppColors.mainDarkBlueColor,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (isEditMode) ...[
                    BlocBuilder<ProductsCubit, ProductsState>(
                      buildWhen: (_, curr) =>
                          curr is ProductsDeleteLoading ||
                          curr is ProductsDeleteSuccess ||
                          curr is ProductsDeleteError,
                      builder: (context, state) {
                        final isDeleting = state is ProductsDeleteLoading;
                        return AppTextButton(
                          text: 'Delete the product',
                          onPressed: isDeleting
                              ? null
                              : () => _confirmDelete(context),
                          textStyle: TextStyles.cairo16BlackMedium.copyWith(
                            color: AppColors.redColor,
                          ),
                          backgroundColor: Colors.transparent,
                          borderRadius: 15.r,
                          borderSide: BorderSide(color: AppColors.redColor),
                          buttonMinSize: const Size(0, 0),
                          padding: EdgeInsets.symmetric(
                            vertical: 16.h,
                            horizontal: 12.w,
                          ),
                        );
                      },
                    ),
                    Gap(16.w),
                  ],
                  BlocBuilder<ProductsCubit, ProductsState>(
                    buildWhen: (_, curr) =>
                        curr is ProductsSaveLoading ||
                        curr is ProductsSaveSuccess ||
                        curr is ProductsSaveError,
                    builder: (context, state) {
                      final isSaving = state is ProductsSaveLoading;
                      return AppTextButton(
                        // FR-025: "Add Product" (create) / "Save Changes" (edit).
                        text: isEditMode ? 'Save Changes' : 'Add Product',
                        isLoading: isSaving,
                        onPressed: isSaving ? null : _onSavePressed,
                        textStyle: TextStyles.cairo16WhiteSemiBold,
                        buttonMinSize: const Size(0, 0),
                        borderRadius: 15.r,
                        padding: EdgeInsets.symmetric(
                          vertical: 16.h,
                          horizontal: 12.w,
                        ),
                      );
                    },
                  ),
                ],
              ),
              Gap(24.h),

              // ── Loading / Error overlay for detail fetch in edit mode ──
              if (isEditMode)
                BlocBuilder<ProductsCubit, ProductsState>(
                  buildWhen: (_, curr) =>
                      curr is ProductsDetailLoading ||
                      curr is ProductsDetailSuccess ||
                      curr is ProductsDetailError,
                  builder: (context, state) {
                    if (state is ProductsDetailLoading) {
                      return const Expanded(
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.mainDarkBlueColor,
                          ),
                        ),
                      );
                    }
                    if (state is ProductsDetailError) {
                      return Expanded(
                        child: Center(
                          child: ErrorRetryWidget(
                            onRetry: () =>
                                cubit.loadProductDetail(widget.productId!),
                          ),
                        ),
                      );
                    }
                    return _FormBody(
                      cubit: cubit,
                      productId: widget.productId,
                      formKey: _formKey,
                      onPickImages: _onPickImages,
                      onPickSizeGuide: _onPickSizeGuide,
                      onRemovePendingImage: _onRemovePendingImage,
                      pendingImages: _pendingImages,
                    );
                  },
                )
              else
                _FormBody(
                  cubit: cubit,
                  productId: null,
                  formKey: _formKey,
                  onPickImages: _onPickImages,
                  onPickSizeGuide: _onPickSizeGuide,
                  onRemovePendingImage: _onRemovePendingImage,
                  pendingImages: _pendingImages,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext ctx) {
    // Capture the cubit from the screen context — the dialog's own context sits
    // above the screen's BlocProvider, so it can't read the cubit itself.
    final cubit = ctx.read<ProductsCubit>();
    AppDialogs.showAppDialog<void>(
      ctx,
      width: 420.w,
      builder: (dialogContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Delete Product', style: TextStyles.cairo22DarkBlueBold),
          Gap(12.h),
          Text(
            'manage_products.delete_confirm'.tr(),
            style: TextStyles.cairo14DarkBlueRegular,
          ),
          Gap(24.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppTextButton(
                text: 'common.cancel'.tr(),
                // Dismiss via the dialog's OWN context so Cancel never tears
                // down the underlying screen route (FR-035 / FR-046).
                onPressed: () => AppDialogs.dismiss(dialogContext),
                backgroundColor: Colors.transparent,
                borderSide: BorderSide(color: AppColors.mainDarkBlueColor),
                textStyle: TextStyles.cairo14DarkBlueMedium,
                buttonMinSize: const Size(0, 0),
                borderRadius: 8,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              ),
              Gap(12.w),
              AppTextButton(
                text: 'common.ok'.tr(),
                onPressed: () {
                  AppDialogs.dismiss(dialogContext);
                  cubit.deleteProduct(widget.productId!);
                },
                backgroundColor: AppColors.redColor,
                textStyle: TextStyles.cairo16WhiteSemiBold,
                buttonMinSize: const Size(0, 0),
                borderRadius: 8,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FormBody extends StatelessWidget {
  const _FormBody({
    required this.cubit,
    required this.productId,
    required this.formKey,
    required this.onPickImages,
    required this.onPickSizeGuide,
    required this.onRemovePendingImage,
    required this.pendingImages,
  });

  final ProductsCubit cubit;
  final String? productId;
  final GlobalKey<FormState> formKey;
  final VoidCallback onPickImages;
  final VoidCallback onPickSizeGuide;
  final void Function(int index) onRemovePendingImage;
  final List<XFile> pendingImages;

  String? _nameValidator(String? value) {
    // Both languages are required; the English name must be provided.
    if ((value ?? '').trim().isEmpty) {
      return 'validators.productNameEnRequired'.tr();
    }
    return null;
  }

  String? _nameArValidator(String? value) {
    // Both languages are required; the Arabic name must be provided.
    if ((value ?? '').trim().isEmpty) {
      return 'validators.productNameArRequired'.tr();
    }
    return null;
  }

  String? _descriptionValidator(String? value) {
    // Both languages are required; the English description must be provided.
    if ((value ?? '').trim().isEmpty) {
      return 'validators.descriptionEnRequired'.tr();
    }
    return null;
  }

  String? _priceValidator(String? value) {
    if (value == null || !AppRegex.isPriceValid(value)) {
      return 'validators.priceInvalid'.tr();
    }
    return null;
  }

  String? _oldPriceValidator(String? value) {
    if (!cubit.isOnOffer) return null;
    final current = double.tryParse(cubit.priceController.text.trim());
    final old = double.tryParse((value ?? '').trim());
    if (old == null || current == null || old <= current) {
      return 'validators.oldPriceInvalid'.tr();
    }
    return null;
  }

  String? _collectionValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'validators.selectCollection'.tr();
    }
    return null;
  }

  String? _categoryValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'validators.selectCategory'.tr();
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left column — General Info, Pricing, Colors, Variants
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    AddProductGeneralInfoCard(
                      nameController: cubit.nameController,
                      nameArController: cubit.nameArController,
                      descriptionController: cubit.descriptionController,
                      descriptionArController: cubit.descriptionArController,
                      nameValidator: _nameValidator,
                      nameArValidator: _nameArValidator,
                      descriptionValidator: _descriptionValidator,
                      // Arabic description is optional — no validator.
                      descriptionArValidator: null,
                    ),
                    Gap(10.h),
                    // "Generate with AI" — drafts the EN description from the
                    // product name + first image (uploads a pending pick if
                    // needed). Vendor edits the result before saving.
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: BlocBuilder<ProductsCubit, ProductsState>(
                        buildWhen: (_, c) =>
                            c is ProductsAiAutofillLoading ||
                            c is ProductsAiAutofillSuccess ||
                            c is ProductsAiAutofillError,
                        builder: (context, state) {
                          final loading = state is ProductsAiAutofillLoading;
                          return AppTextButton(
                            text: 'Generate with AI',
                            prefixIcon: Icon(
                              Icons.auto_awesome_outlined,
                              color: Colors.white,
                              size: 18.sp,
                            ),
                            isLoading: loading,
                            buttonMinSize: Size(0, 40.h),
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            onPressed: loading
                                ? null
                                : () => cubit.autofillFromImages(
                                    pendingImages: pendingImages,
                                  ),
                          );
                        },
                      ),
                    ),
                    Gap(16.h),
                    BlocBuilder<ProductsCubit, ProductsState>(
                      buildWhen: (_, current) =>
                          current is ProductsVariantsChanged ||
                          current is ProductsDetailSuccess,
                      builder: (context, _) => AddProductSizeGuideCard(
                        url: cubit.sizeGuideUrl,
                        pendingFile: cubit.pendingSizeGuide,
                        onPick: onPickSizeGuide,
                        onRemove: cubit.clearSizeGuide,
                      ),
                    ),
                    Gap(16.h),
                    BlocBuilder<ProductsCubit, ProductsState>(
                      buildWhen: (_, current) =>
                          current is ProductsVariantsChanged,
                      builder: (context, _) => AddProductPricingCard(
                        priceController: cubit.priceController,
                        oldPriceController: cubit.oldPriceController,
                        isOnOffer: cubit.isOnOffer,
                        savingPercent: cubit.offerSavingPercent,
                        onOfferChanged: cubit.setOnOffer,
                        onPriceChanged: cubit.refreshOfferFeedback,
                        priceValidator: _priceValidator,
                        oldPriceValidator: _oldPriceValidator,
                      ),
                    ),
                    Gap(16.h),
                    const AddProductSizesCard(),
                    Gap(16.h),
                    const AddProductMadeToOrderCard(),
                    Gap(16.h),
                    const AddProductColorsCard(),
                    Gap(16.h),
                    const AddProductInventoryCard(),
                    Gap(16.h),
                    // Delivery window + notes. Rebuilds on the variants-changed
                    // signal so picking "Custom" reveals the notes field.
                    BlocBuilder<ProductsCubit, ProductsState>(
                      buildWhen: (_, c) => c is ProductsVariantsChanged,
                      builder: (context, _) => AddProductDeliveryCard(
                        selectedDeliveryTime: cubit.deliveryTime,
                        onChanged: cubit.setDeliveryTime,
                        notesController: cubit.deliveryNotesController,
                      ),
                    ),
                    Gap(16.h),
                    const AddProductLabelsCard(),
                    Gap(16.h),
                    AddProductOrderQuantityCard(
                      minController: cubit.minOrderQtyController,
                      maxController: cubit.maxOrderQtyController,
                    ),
                    // Variants are generated automatically from the selected
                    // sizes × colors on Save (no manual Variants card / button).
                  ],
                ),
              ),
              Gap(20.w),
              // Right column — Upload, Collection, Category
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    // At least one image required (validated on Save). Reads the
                    // live persisted + pending images so a pick clears the error
                    // on the next validate().
                    FormField<bool>(
                      validator: (_) {
                        final hasImage =
                            cubit.uploadedImageUrls.isNotEmpty ||
                            pendingImages.isNotEmpty;
                        return hasImage
                            ? null
                            : 'validators.imageRequired'.tr();
                      },
                      builder: (state) {
                        final hasImage =
                            cubit.uploadedImageUrls.isNotEmpty ||
                            pendingImages.isNotEmpty;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BlocBuilder<ProductsCubit, ProductsState>(
                              buildWhen: (_, c) =>
                                  c is ProductsUploadedImagesChanged,
                              builder: (context, _) => AddProductUploadCard(
                                imageUrls: cubit.uploadedImageUrls,
                                pendingFiles: pendingImages,
                                onPickImages: onPickImages,
                                onRemoveUploaded: cubit.removeUploadedImage,
                                onRemovePending: onRemovePendingImage,
                              ),
                            ),
                            // Hide the error as soon as an image exists, even
                            // before the next validate() clears the field state.
                            if (state.hasError && !hasImage)
                              Padding(
                                padding: EdgeInsets.only(top: 6.h, left: 8.w),
                                child: Text(
                                  state.errorText!,
                                  style: TextStyles.cairo14RedBold,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    Gap(16.h),
                    BlocBuilder<ProductsCubit, ProductsState>(
                      buildWhen: (_, curr) =>
                          curr is ProductsCollectionsLoading ||
                          curr is ProductsCollectionsSuccess ||
                          curr is ProductsCollectionsError,
                      builder: (context, state) {
                        return AddProductCollectionCard(
                          collections: cubit.collections,
                          isLoading: state is ProductsCollectionsLoading,
                          selectedCollectionId: cubit.selectedCollectionId,
                          validator: _collectionValidator,
                          onChanged: (id) => cubit.onCollectionChanged(id),
                        );
                      },
                    ),
                    Gap(16.h),
                    BlocBuilder<ProductsCubit, ProductsState>(
                      buildWhen: (_, curr) =>
                          curr is ProductsSubcategoriesLoading ||
                          curr is ProductsSubcategoriesSuccess ||
                          curr is ProductsSubcategoriesError,
                      builder: (context, state) {
                        return AddProductCategoryCard(
                          subcategories: cubit.subcategories,
                          isLoading: state is ProductsSubcategoriesLoading,
                          selectedCategoryId: cubit.selectedCategoryId,
                          validator: _categoryValidator,
                          onChanged: (v) => cubit.selectedCategoryId = v,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
