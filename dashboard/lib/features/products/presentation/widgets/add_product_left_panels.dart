import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_dropdown_field.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/features/products/presentation/cubits/products_cubit.dart';
import 'package:labees_dashboard/features/products/presentation/cubits/products_state.dart';
import 'package:labees_dashboard/features/products/domain/product_size_options.dart';
import 'package:labees_dashboard/features/products/data/models/product_variant_model.dart';

// ─────────────────────── Pricing Card ───────────────────────

class AddProductPricingCard extends StatelessWidget {
  const AddProductPricingCard({
    super.key,
    required this.priceController,
    required this.oldPriceController,
    required this.isOnOffer,
    required this.onOfferChanged,
    required this.onPriceChanged,
    this.savingPercent,
    this.priceValidator,
    this.oldPriceValidator,
  });

  final TextEditingController priceController;
  final TextEditingController oldPriceController;
  final bool isOnOffer;
  final ValueChanged<bool> onOfferChanged;
  final VoidCallback onPriceChanged;
  final double? savingPercent;
  final String? Function(String?)? priceValidator;
  final String? Function(String?)? oldPriceValidator;

  @override
  Widget build(BuildContext context) {
    return _BasePanel(
      title: 'Pricing',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            value: isOnOffer,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'add_product.on_offer'.tr(),
              style: TextStyles.cairo14DarkBlueMedium,
            ),
            onChanged: onOfferChanged,
          ),
          if (isOnOffer) ...[
            Text(
              'add_product.offer_hint'.tr(),
              style: TextStyles.cairo14greyBlueRegular,
            ),
            Gap(12.h),
          ],
          Text(
            'add_product.current_price'.tr(),
            style: TextStyles.cairo14greyBlueRegular,
          ),
          Gap(8.h),
          Row(
            children: [
              // Currency prefix — the whole app prices in QAR.
              Padding(
                padding: EdgeInsets.only(right: 8.w),
                child: Text('QAR', style: TextStyles.cairo14DarkBlueMedium),
              ),
              Expanded(
                child: _buildTextField(
                  hintText: '0.00',
                  controller: priceController,
                  validator: priceValidator,
                  onChanged: (_) => onPriceChanged(),
                ),
              ),
            ],
          ),
          if (isOnOffer) ...[
            Gap(12.h),
            Text(
              'add_product.old_price'.tr(),
              style: TextStyles.cairo14greyBlueRegular,
            ),
            Gap(8.h),
            Row(
              children: [
                Padding(
                  padding: EdgeInsets.only(right: 8.w),
                  child: Text('QAR', style: TextStyles.cairo14DarkBlueMedium),
                ),
                Expanded(
                  child: _buildTextField(
                    hintText: 'add_product.old_price_hint'.tr(),
                    controller: oldPriceController,
                    validator: oldPriceValidator,
                    onChanged: (_) => onPriceChanged(),
                  ),
                ),
              ],
            ),
            if (savingPercent != null) ...[
              Gap(8.h),
              Text(
                'add_product.saving_percent'.tr(
                  namedArgs: {'percent': savingPercent!.toStringAsFixed(1)},
                ),
                style: TextStyles.cairo14DarkBlueMedium,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

// ─────────────────────── Delivery Card ───────────────────────

/// Delivery time window + optional notes. A "Custom" selection reveals the
/// notes field (required by the backend for custom windows).
class AddProductDeliveryCard extends StatelessWidget {
  const AddProductDeliveryCard({
    super.key,
    required this.selectedDeliveryTime,
    required this.onChanged,
    required this.notesController,
  });

  final DeliveryTime? selectedDeliveryTime;
  final ValueChanged<DeliveryTime?> onChanged;
  final TextEditingController notesController;

  @override
  Widget build(BuildContext context) {
    return _BasePanel(
      title: 'Delivery',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Delivery Time', style: TextStyles.cairo14greyBlueRegular),
          Gap(8.h),
          AppDropdownField<DeliveryTime>(
            hintText: 'Select delivery time',
            value: selectedDeliveryTime,
            isClearable: true,
            width: double.infinity,
            onChanged: onChanged,
            items: DeliveryTime.values
                .map((d) => DropdownMenuItem(value: d, child: Text(d.label)))
                .toList(),
          ),
          if (selectedDeliveryTime == DeliveryTime.custom) ...[
            Gap(12.h),
            Text('Delivery Notes', style: TextStyles.cairo14greyBlueRegular),
            Gap(8.h),
            _buildTextField(
              hintText: 'E.g. "Custom sizes take an extra 3 days."',
              controller: notesController,
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────── Made-to-order Card ───────────────────────

class AddProductMadeToOrderCard extends StatefulWidget {
  const AddProductMadeToOrderCard({super.key});

  @override
  State<AddProductMadeToOrderCard> createState() =>
      _AddProductMadeToOrderCardState();
}

class _AddProductMadeToOrderCardState extends State<AddProductMadeToOrderCard> {
  final TextEditingController _fieldController = TextEditingController();

  @override
  void dispose() {
    _fieldController.dispose();
    super.dispose();
  }

  void _addField() {
    final value = _fieldController.text.trim();
    if (value.isEmpty) return;
    final error = context.read<ProductsCubit>().addMeasurementField(value);
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.tr())));
      return;
    }
    _fieldController.clear();
  }

  /// Common tailoring measurements offered as one-tap chips so the vendor adds
  /// clean *labels* instead of typing values by mistake.
  static const List<String> _quickPickFields = [
    'Length',
    'Shoulder',
    'Sleeve',
    'Bust',
    'Waist',
  ];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();

    return _BasePanel(
      title: 'add_product.made_to_order'.tr(),
      child: BlocBuilder<ProductsCubit, ProductsState>(
        buildWhen: (_, current) => current is ProductsVariantsChanged,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              value: cubit.madeToOrder,
              activeThumbColor: AppColors.mainDarkBlueColor,
              contentPadding: EdgeInsets.zero,
              title: Text(
                'add_product.made_to_order'.tr(),
                style: TextStyles.cairo16BlackMedium,
              ),
              subtitle: Text(
                'add_product.made_to_order_hint'.tr(),
                style: TextStyles.cairo12greyBlueRegular,
              ),
              onChanged: cubit.setMadeToOrder,
            ),
            if (cubit.madeToOrder) ...[
              Gap(12.h),
              Text(
                'add_product.measurement_fields'.tr(),
                style: TextStyles.cairo14DarkBlueMedium,
              ),
              Gap(4.h),
              Text(
                'add_product.measurement_field_helper'.tr(),
                style: TextStyles.cairo12greyBlueRegular,
              ),
              Gap(8.h),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      hintText: 'add_product.measurement_field_hint'.tr(),
                      controller: _fieldController,
                      onFieldSubmitted: (_) => _addField(),
                    ),
                  ),
                  Gap(8.w),
                  IconButton(
                    tooltip: 'add_product.add_measurement_field'.tr(),
                    onPressed: _addField,
                    icon: const Icon(Icons.add_circle),
                    color: AppColors.mainDarkBlueColor,
                  ),
                ],
              ),
              // Quick-pick chips for common measurements not already added.
              Builder(
                builder: (context) {
                  final remaining = _quickPickFields
                      .where(
                        (f) => !cubit.measurementFields.any(
                          (m) => m.toLowerCase() == f.toLowerCase(),
                        ),
                      )
                      .toList();
                  if (remaining.isEmpty) return const SizedBox.shrink();
                  return Padding(
                    padding: EdgeInsets.only(top: 12.h),
                    child: Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: remaining
                          .map(
                            (field) => ActionChip(
                              label: Text(
                                field,
                                style: TextStyles.cairo14DarkBlueRegular,
                              ),
                              avatar: Icon(
                                Icons.add,
                                size: 16.sp,
                                color: AppColors.mainDarkBlueColor,
                              ),
                              backgroundColor: AppColors.offWhiteColor,
                              side: BorderSide.none,
                              onPressed: () => cubit.addMeasurementField(field),
                            ),
                          )
                          .toList(),
                    ),
                  );
                },
              ),
              if (cubit.measurementFields.isNotEmpty) ...[
                Gap(12.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: cubit.measurementFields
                      .map(
                        (field) => InputChip(
                          label: Text(
                            field,
                            style: TextStyles.cairo14DarkBlueRegular,
                          ),
                          deleteIcon: Icon(Icons.close, size: 18.sp),
                          deleteIconColor: AppColors.mainDarkBlueColor,
                          backgroundColor: AppColors.offWhiteColor,
                          side: BorderSide.none,
                          onDeleted: () => cubit.removeMeasurementField(field),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────── Product Labels Card ───────────────────────

/// Vendor-managed labels (e.g. "New Collection", "Clearance Sale") applied to
/// the product as selectable chips. The label list itself is managed from
/// Store Settings → Product Labels; this card only picks from it.
class AddProductLabelsCard extends StatelessWidget {
  const AddProductLabelsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();

    return _BasePanel(
      title: 'add_product.labels'.tr(),
      child: BlocBuilder<ProductsCubit, ProductsState>(
        buildWhen: (_, current) => current is ProductsVariantsChanged,
        builder: (context, _) {
          if (cubit.availableLabels.isEmpty) {
            return Text(
              'add_product.no_labels_hint'.tr(),
              style: TextStyles.cairo12greyBlueRegular,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'add_product.labels_hint'.tr(),
                style: TextStyles.cairo12greyBlueRegular,
              ),
              Gap(12.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: cubit.availableLabels
                    .map(
                      (label) => FilterChip(
                        label: Text(
                          label.name,
                          style: TextStyles.cairo14DarkBlueRegular,
                        ),
                        selected: cubit.selectedLabelIds.contains(label.id),
                        selectedColor: AppColors.mainDarkBlueColor.withValues(
                          alpha: 0.15,
                        ),
                        checkmarkColor: AppColors.mainDarkBlueColor,
                        backgroundColor: AppColors.offWhiteColor,
                        side: BorderSide.none,
                        onSelected: (_) => cubit.toggleLabel(label.id),
                      ),
                    )
                    .toList(),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────── Order Quantity Card ───────────────────────

/// Minimum / maximum quantity a customer may order (0 = no limit).
class AddProductOrderQuantityCard extends StatelessWidget {
  const AddProductOrderQuantityCard({
    super.key,
    required this.minController,
    required this.maxController,
  });

  final TextEditingController minController;
  final TextEditingController maxController;

  @override
  Widget build(BuildContext context) {
    return _BasePanel(
      title: 'Order Quantity',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Minimum order quantity',
            style: TextStyles.cairo14greyBlueRegular,
          ),
          Gap(8.h),
          _buildTextField(
            hintText: '1',
            controller: minController,
            keyboardType: TextInputType.number,
          ),
          Gap(4.h),
          Text(
            'Minimum quantity to place an order. 0 = no limit.',
            style: TextStyles.cairo12greyBlueRegular,
          ),
          Gap(16.h),
          Text(
            'Maximum order quantity',
            style: TextStyles.cairo14greyBlueRegular,
          ),
          Gap(8.h),
          _buildTextField(
            hintText: '0',
            controller: maxController,
            keyboardType: TextInputType.number,
          ),
          Gap(4.h),
          Text(
            'Maximum quantity to place an order. 0 = no limit.',
            style: TextStyles.cairo12greyBlueRegular,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────── Sizes Card ───────────────────────

class AddProductSizesCard extends StatelessWidget {
  const AddProductSizesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsCubit, ProductsState>(
      buildWhen: (_, current) => current is ProductsVariantsChanged,
      builder: (context, _) {
        final cubit = context.read<ProductsCubit>();
        final sizeKind = cubit.selectedSizeKind;
        final sectionTitle = switch (sizeKind) {
          ProductSizeKind.footwear => 'add_product.shoe_sizes'.tr(),
          ProductSizeKind.volume => 'add_product.volumes'.tr(),
          ProductSizeKind.clothing => 'add_product.sizes'.tr(),
        };
        final chooseText = switch (sizeKind) {
          ProductSizeKind.footwear => 'add_product.choose_shoe_sizes'.tr(),
          ProductSizeKind.volume => 'add_product.choose_volumes'.tr(),
          ProductSizeKind.clothing => 'add_product.choose_sizes'.tr(),
        };
        final selectedCount = cubit.selectedSizes.length;
        return _BasePanel(
          // Uses the same bold heading treatment as Delivery.
          title: sectionTitle,
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.only(bottom: 8.h),
              title: Text(chooseText, style: TextStyles.cairo14DarkBlueMedium),
              subtitle: Text(
                selectedCount == 0
                    ? 'add_product.variant_options_optional'.tr()
                    : 'add_product.selected_count'.tr(
                        namedArgs: {'count': '$selectedCount'},
                      ),
                style: TextStyles.cairo12greyBlueRegular,
              ),
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: cubit.availableSizeOptions.map((size) {
                      final isSelected = cubit.selectedSizes.contains(size);
                      return FilterChip(
                        selected: isSelected,
                        label: Text(size),
                        showCheckmark: true,
                        selectedColor: AppColors.mainDarkBlueColor,
                        checkmarkColor: Colors.white,
                        backgroundColor: AppColors.offWhiteColor,
                        labelStyle: isSelected
                            ? TextStyles.cairo13DarkBlueSemiBold.copyWith(
                                color: Colors.white,
                              )
                            : TextStyles.cairo13DarkBlueSemiBold,
                        side: BorderSide.none,
                        onSelected: (_) => cubit.toggleSize(size),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────── Colors Card ───────────────────────

// Multi-select color palette grouped by family (Pronto-style). Selection (hex
// strings) lives in the cubit and feeds variant generation. A custom color may
// carry an optional name so the customer sees "Rust" instead of "#7A3B2A".
class AddProductColorsCard extends StatefulWidget {
  const AddProductColorsCard({super.key});

  @override
  State<AddProductColorsCard> createState() => _AddProductColorsCardState();
}

class _AddProductColorsCardState extends State<AddProductColorsCard> {
  final TextEditingController _hexController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  final ScrollController _colorScrollController = ScrollController();

  @override
  void dispose() {
    _hexController.dispose();
    _nameController.dispose();
    _colorScrollController.dispose();
    super.dispose();
  }

  Future<void> _pickColorImage(String hex) async {
    final picked = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    context.read<ProductsCubit>().setColorImage(hex, picked);
  }

  void _addCustom() {
    final hex = _normalizeHex(_hexController.text);
    if (hex == null) return;
    context.read<ProductsCubit>().addCustomColor(
      hex,
      name: _nameController.text,
    );
    _hexController.clear();
    _nameController.clear();
  }

  /// Accepts `#RGB`/`#RRGGBB` (with or without the leading `#`); returns the
  /// normalized `#RRGGBB`-style hex, or null when invalid.
  String? _normalizeHex(String raw) {
    var value = raw.trim().toUpperCase().replaceAll('#', '');
    if (!RegExp(r'^[0-9A-F]{3}$|^[0-9A-F]{6}$').hasMatch(value)) return null;
    return '#$value';
  }

  Widget _swatch(ProductsCubit cubit, String hex) {
    final isSelected = cubit.selectedColorHexes.contains(hex);
    final previewPath = cubit.colorImagePreviewPath(hex);
    return InkWell(
      onTap: () => cubit.toggleColor(hex),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: _hexToColor(hex),
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? AppColors.mainDarkBlueColor
                    : AppColors.offWhiteColor,
                width: isSelected ? 3 : 1,
              ),
            ),
            child: isSelected
                ? Icon(Icons.check, size: 18.sp, color: _onColor(hex))
                : null,
          ),
          Gap(4.h),
          SizedBox(
            width: 52.r,
            child: Text(
              cubit.colorNameForHex(hex),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.cairo12greyBlueRegular,
            ),
          ),
          // Per-color image (Pronto): only for selected colors. Shows the picked
          // thumbnail (tap to replace) or a camera button to add one.
          if (isSelected) ...[
            Gap(4.h),
            InkWell(
              onTap: () => _pickColorImage(hex),
              child: Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6.r),
                  border: Border.all(color: AppColors.offWhiteColor),
                  color: AppColors.heavyOffWhiteColor,
                ),
                clipBehavior: Clip.antiAlias,
                child: previewPath != null
                    ? Image.network(previewPath, fit: BoxFit.cover)
                    : Icon(
                        Icons.add_a_photo_outlined,
                        size: 18.sp,
                        color: AppColors.greyBlueColor,
                      ),
              ),
            ),
            if (previewPath != null)
              InkWell(
                onTap: () => cubit.removeColorImage(hex),
                child: Text(
                  'add_product.remove_color_image'.tr(),
                  style: TextStyles.cairo12greyBlueRegular,
                ),
              ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();
    return _BasePanel(
      title: 'add_product.color_options'.tr(),
      child: BlocBuilder<ProductsCubit, ProductsState>(
        buildWhen: (_, curr) => curr is ProductsVariantsChanged,
        builder: (context, _) {
          // Any custom-picked hexes not part of a preset group.
          final presetHexes = ProductsCubit.colorPalette.keys.toSet();
          final customHexes = cubit.selectedColorHexes
              .where((h) => !presetHexes.contains(h))
              .toList();
          final selectedCount = cubit.selectedColorHexes.length;
          return Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              title: Text(
                'add_product.choose_colors'.tr(),
                style: TextStyles.cairo14DarkBlueMedium,
              ),
              subtitle: Text(
                selectedCount == 0
                    ? 'add_product.variant_options_optional'.tr()
                    : 'add_product.selected_count'.tr(
                        namedArgs: {'count': '$selectedCount'},
                      ),
                style: TextStyles.cairo12greyBlueRegular,
              ),
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: 380.h),
                  child: Scrollbar(
                    controller: _colorScrollController,
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      controller: _colorScrollController,
                      padding: EdgeInsetsDirectional.only(end: 12.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final entry
                              in ProductsCubit.colorGroups.entries) ...[
                            Text(
                              entry.key,
                              style: TextStyles.cairo14DarkBlueMedium,
                            ),
                            Gap(8.h),
                            Wrap(
                              spacing: 8.w,
                              runSpacing: 8.h,
                              children: entry.value.keys
                                  .map((hex) => _swatch(cubit, hex))
                                  .toList(),
                            ),
                            Gap(16.h),
                          ],
                          if (customHexes.isNotEmpty) ...[
                            Text(
                              'add_product.custom_colors_section'.tr(),
                              style: TextStyles.cairo14DarkBlueMedium,
                            ),
                            Gap(8.h),
                            Wrap(
                              spacing: 8.w,
                              runSpacing: 8.h,
                              children: customHexes
                                  .map((hex) => _swatch(cubit, hex))
                                  .toList(),
                            ),
                            Gap(16.h),
                          ],
                          Text(
                            'add_product.custom_color'.tr(),
                            style: TextStyles.cairo14DarkBlueMedium,
                          ),
                          Gap(8.h),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildTextField(
                                  hintText: 'add_product.custom_color_hint'
                                      .tr(),
                                  controller: _hexController,
                                ),
                              ),
                              Gap(8.w),
                              Expanded(
                                child: _buildTextField(
                                  hintText: 'add_product.custom_color_name_hint'
                                      .tr(),
                                  controller: _nameController,
                                ),
                              ),
                              Gap(8.w),
                              IconButton(
                                onPressed: _addCustom,
                                icon: const Icon(Icons.add_circle),
                                color: AppColors.mainDarkBlueColor,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────── Inventory Card ───────────────────────

/// Simple inventory setup: one quantity for a product without options, or one
/// quantity per generated variant. A single low-stock threshold applies to all
/// rows so vendors do not have to repeat the same setting six times.
class AddProductInventoryCard extends StatefulWidget {
  const AddProductInventoryCard({super.key});

  @override
  State<AddProductInventoryCard> createState() =>
      _AddProductInventoryCardState();
}

class _AddProductInventoryCardState extends State<AddProductInventoryCard> {
  final Map<String, TextEditingController> _controllers = {};

  String _variantKey(ProductVariantModel variant) =>
      '${variant.size ?? ''}|${variant.colorHex ?? variant.color ?? ''}';

  String _statusKey(int quantity, int threshold) {
    if (quantity <= 0) return 'add_product.stock_status_out';
    if (threshold > 0 && quantity <= threshold) {
      return 'add_product.stock_status_low';
    }
    return 'add_product.stock_status_in';
  }

  Color _statusColor(int quantity, int threshold) {
    if (quantity <= 0) return AppColors.redColor;
    if (threshold > 0 && quantity <= threshold) {
      return const Color(0xFFB7791F);
    }
    return const Color(0xFF2E7D32);
  }

  Widget _labeledQuantityField({
    required String label,
    required String hintText,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyles.cairo14greyBlueRegular),
          Gap(6.h),
          _buildTextField(
            hintText: hintText,
            controller: controller,
            keyboardType: TextInputType.number,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _statusText(int quantity, int threshold) {
    return Text(
      _statusKey(quantity, threshold).tr(),
      style: TextStyles.cairo12greyBlueRegular.copyWith(
        color: _statusColor(quantity, threshold),
        fontWeight: FontWeight.w600,
      ),
    );
  }

  void _syncControllers(List<ProductVariantModel> variants) {
    final activeKeys = variants.map(_variantKey).toSet();

    for (final variant in variants) {
      final key = _variantKey(variant);
      _controllers.putIfAbsent(
        key,
        () => TextEditingController(
          text: variant.stock == null ? '' : '${variant.stock}',
        ),
      );
    }

    final staleKeys = _controllers.keys
        .where((key) => !activeKeys.contains(key))
        .toList();
    for (final key in staleKeys) {
      _controllers.remove(key)?.dispose();
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();
    return _BasePanel(
      title: 'add_product.inventory'.tr(),
      child: BlocBuilder<ProductsCubit, ProductsState>(
        buildWhen: (_, current) => current is ProductsVariantsChanged,
        builder: (context, _) {
          final variants = cubit.variants;
          _syncControllers(variants);

          if (variants.isEmpty) {
            final quantity = int.tryParse(cubit.stockController.text) ?? 0;
            final threshold =
                int.tryParse(cubit.lowStockThresholdController.text) ?? 5;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  value: cubit.inventoryTracked,
                  activeThumbColor: AppColors.mainDarkBlueColor,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'add_product.track_inventory'.tr(),
                    style: TextStyles.cairo14DarkBlueMedium,
                  ),
                  subtitle: Text(
                    'add_product.track_inventory_hint'.tr(),
                    style: TextStyles.cairo12greyBlueRegular,
                  ),
                  onChanged: cubit.setInventoryTracked,
                ),
                if (cubit.inventoryTracked) ...[
                  Gap(8.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _labeledQuantityField(
                        label: 'add_product.stock_quantity'.tr(),
                        hintText: '0',
                        controller: cubit.stockController,
                        onChanged: (value) {
                          if (int.tryParse(value.trim()) != null ||
                              value.trim().isEmpty) {
                            setState(() {});
                          }
                        },
                      ),
                      Gap(12.w),
                      _labeledQuantityField(
                        label: 'add_product.low_stock_threshold'.tr(),
                        hintText: '5',
                        controller: cubit.lowStockThresholdController,
                        onChanged: (value) {
                          if (int.tryParse(value.trim()) != null ||
                              value.trim().isEmpty) {
                            setState(() {});
                          }
                        },
                      ),
                    ],
                  ),
                  Gap(8.h),
                  Text(
                    'add_product.stock_status'.tr(),
                    style: TextStyles.cairo14DarkBlueMedium,
                  ),
                  Gap(4.h),
                  _statusText(quantity, threshold),
                  Gap(8.h),
                  Text(
                    'add_product.low_stock_threshold_hint'.tr(),
                    style: TextStyles.cairo12greyBlueRegular,
                  ),
                ],
                Gap(8.h),
                Text(
                  'add_product.inventory_choose_options'.tr(),
                  style: TextStyles.cairo12greyBlueRegular,
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'add_product.inventory_hint'.tr(),
                style: TextStyles.cairo12greyBlueRegular,
              ),
              Gap(12.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _labeledQuantityField(
                    label: 'add_product.low_stock_threshold'.tr(),
                    hintText: '5',
                    controller: cubit.lowStockThresholdController,
                    onChanged: (_) => setState(() {}),
                  ),
                  const Spacer(),
                ],
              ),
              Gap(12.h),
              ...List.generate(variants.length, (index) {
                final variant = variants[index];
                final parts = <String>[
                  if (variant.size?.trim().isNotEmpty == true)
                    variant.size!.trim(),
                  if (variant.color?.trim().isNotEmpty == true)
                    variant.color!.trim(),
                ];
                final label = parts.isEmpty
                    ? 'Variant ${index + 1}'
                    : parts.join(' · ');
                final controller = _controllers[_variantKey(variant)]!;

                final quantity = int.tryParse(controller.text) ?? 0;
                final threshold =
                    int.tryParse(cubit.lowStockThresholdController.text) ?? 5;

                return Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.cairo14DarkBlueMedium,
                        ),
                      ),
                      SizedBox(
                        width: 120.w,
                        child: _buildTextField(
                          hintText: '0',
                          controller: controller,
                          keyboardType: TextInputType.number,
                          onChanged: (value) {
                            final stock = int.tryParse(value.trim());
                            if (stock != null && stock >= 0) {
                              cubit.setVariantStockAt(index, stock);
                            } else if (value.trim().isEmpty) {
                              cubit.setVariantStockAt(index, 0);
                            }
                            setState(() {});
                          },
                        ),
                      ),
                      SizedBox(width: 12.w),
                      SizedBox(
                        width: 90.w,
                        child: _statusText(quantity, threshold),
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

/// Parses a `#RGB`/`#RRGGBB` hex into a [Color]; falls back to grey on garbage.
Color _hexToColor(String hex) {
  var value = hex.toUpperCase().replaceAll('#', '');
  if (value.length == 3) {
    value = value.split('').map((c) => '$c$c').join();
  }
  if (value.length != 6) return const Color(0xFF9E9E9E);
  return Color(int.parse('FF$value', radix: 16));
}

/// Picks a check-mark color (black/white) with enough contrast on [hex].
Color _onColor(String hex) {
  final c = _hexToColor(hex);
  final luminance = c.computeLuminance();
  return luminance > 0.5 ? Colors.black : Colors.white;
}

// ─────────────────────── Shared Helpers ───────────────────────

Widget _buildTextField({
  required String hintText,
  TextEditingController? controller,
  String? Function(String?)? validator,
  TextInputType? keyboardType,
  ValueChanged<String>? onFieldSubmitted,
  ValueChanged<String>? onChanged,
}) {
  return AppTextFormField(
    hintText: hintText,
    controller: controller,
    keyboardType: keyboardType,
    onFieldSubmitted: onFieldSubmitted,
    onChanged: onChanged,
    validator: validator ?? (_) => null,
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
