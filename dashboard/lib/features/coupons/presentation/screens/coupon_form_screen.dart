import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/features/coupons/data/models/coupon_model.dart';
import 'package:labees_dashboard/features/coupons/data/models/coupon_request_model.dart';
import 'package:labees_dashboard/features/coupons/presentation/cubits/coupons_cubit.dart';
import 'package:labees_dashboard/features/coupons/presentation/cubits/coupons_state.dart';
import 'package:labees_dashboard/features/coupons/presentation/screens/coupons_list_screen.dart';
import 'package:labees_dashboard/features/products/data/models/product_list_item_model.dart';
import 'package:labees_dashboard/features/products/data/repos/products_repo_impl.dart';
import 'package:labees_dashboard/features/categories/data/models/category_model.dart';
import 'package:labees_dashboard/features/categories/data/repos/categories_repo_impl.dart';
import 'package:labees_dashboard/features/vendor/data/services/brand_service.dart';

class CouponFormScreen extends StatelessWidget {
  static const String routePath = '/vendor/coupons/edit';

  final CouponModel? existing;
  const CouponFormScreen({super.key, this.existing});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: GetIt.instance<CouponsCubit>(),
      child: _CouponForm(existing: existing),
    );
  }
}

class _CouponForm extends StatefulWidget {
  final CouponModel? existing;
  const _CouponForm({this.existing});

  @override
  State<_CouponForm> createState() => _CouponFormState();
}

class _CouponFormState extends State<_CouponForm> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _value = TextEditingController(text: '0');
  final _cap = TextEditingController();
  final _totalUses = TextEditingController();
  final _perCustomer = TextEditingController(text: '1');
  final _minOrder = TextEditingController(text: '0');
  String _discountType = 'percentage';
  String _appliesTo = 'all';
  bool _firstOrderOnly = false;
  bool _isActive = true;
  List<ProductListItem> _products = const [];
  List<CategoryModel> _categories = const [];
  Set<String> _selectedProductIds = {};
  Set<String> _selectedCategoryIds = {};
  bool _targetsLoading = true;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _code.text = e.code;
      _name.text = e.name;
      _desc.text = e.description ?? '';
      _value.text = '${e.value}';
      _cap.text = e.maxDiscountCap?.toString() ?? '';
      _totalUses.text = e.totalUses?.toString() ?? '';
      _perCustomer.text = '${e.usesPerCustomer}';
      _minOrder.text = '${e.minOrder ?? 0}';
      _discountType = e.discountType;
      _appliesTo = e.appliesTo;
      _firstOrderOnly = e.firstOrderOnly;
      _isActive = e.isActive;
      _selectedProductIds = e.productIds.toSet();
      _selectedCategoryIds = e.categoryIds.toSet();
    }
    _loadTargets();
  }

  Future<void> _loadTargets() async {
    final brandId = await GetIt.instance<BrandService>().ensureBrandId();
    final productsResult = await GetIt.instance<ProductsRepoImpl>().getProducts(
      brandId: brandId,
      page: 1,
      limit: 100,
    );
    final categoriesResult = await GetIt.instance<CategoriesRepoImpl>()
        .fetchCategories(limit: 1000);
    if (!mounted) return;
    productsResult.fold((_) {}, (data) => _products = data.products);
    categoriesResult.fold(
      (_) {},
      (data) => _categories = data.categories ?? const [],
    );
    setState(() => _targetsLoading = false);
  }

  @override
  void dispose() {
    for (final c in [
      _code,
      _name,
      _desc,
      _value,
      _cap,
      _totalUses,
      _perCustomer,
      _minOrder,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _generate() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random();
    setState(() {
      _code.text = List.generate(
        12,
        (_) => chars[r.nextInt(chars.length)],
      ).join();
    });
  }

  void _save() {
    if (_name.text.trim().isEmpty) {
      AppNotifications.showError(context, 'Name is required');
      return;
    }
    if (_appliesTo == 'products' && _selectedProductIds.isEmpty) {
      AppNotifications.showError(context, 'Select at least one product');
      return;
    }
    if (_appliesTo == 'categories' && _selectedCategoryIds.isEmpty) {
      AppNotifications.showError(context, 'Select at least one category');
      return;
    }
    num? parseNum(String s) => s.trim().isEmpty ? null : num.tryParse(s.trim());
    final body = CouponRequestModel(
      code: _code.text.trim().isEmpty ? null : _code.text.trim(),
      name: _name.text.trim(),
      description: _desc.text.trim().isEmpty ? null : _desc.text.trim(),
      discountType: _discountType,
      value: _discountType == 'free_shipping'
          ? 0
          : (num.tryParse(_value.text.trim()) ?? 0),
      maxDiscountCap: parseNum(_cap.text),
      totalUses: parseNum(_totalUses.text),
      usesPerCustomer: num.tryParse(_perCustomer.text.trim()) ?? 1,
      minOrder: parseNum(_minOrder.text),
      firstOrderOnly: _firstOrderOnly,
      appliesTo: _appliesTo,
      productIds: _appliesTo == 'products'
          ? _selectedProductIds.toList()
          : const [],
      categoryIds: _appliesTo == 'categories'
          ? _selectedCategoryIds.toList()
          : const [],
      isActive: _isActive,
    );
    final cubit = context.read<CouponsCubit>();
    if (widget.existing == null) {
      cubit.createCoupon(body);
    } else {
      cubit.updateCoupon(widget.existing!.id, body);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<CouponsCubit, CouponsState>(
        listener: (ctx, state) {
          if (state is CouponsSaved) {
            AppNotifications.showSuccess(ctx, 'Coupon saved');
            ctx.go(CouponsListScreen.routePath);
          } else if (state is CouponsSaveError) {
            AppNotifications.showError(ctx, state.message);
          }
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.existing == null
                            ? 'Create Coupon'
                            : 'Edit Coupon',
                        style: TextStyles.cairo22DarkBlueBold,
                      ),
                      // Bounded width — AppTextButton has minimumSize width=infinity,
                      // which crashes layout when the parent isn't width-bounded.
                      SizedBox(
                        width: 180.w,
                        child: AppTextButton(
                          text: widget.existing == null
                              ? 'Create Coupon'
                              : 'Save Coupon',
                          onPressed: _save,
                          textStyle: TextStyles.cairo14WhiteBold,
                        ),
                      ),
                    ],
                  ),
                  Gap(20.h),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _section('Coupon Code'),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _code,
                              decoration: const InputDecoration(
                                hintText: 'Leave empty to auto-generate',
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _generate,
                            child: const Text('Generate'),
                          ),
                        ],
                      ),
                      Gap(12.h),
                      TextField(
                        controller: _name,
                        decoration: const InputDecoration(
                          labelText: 'Name *',
                          hintText: 'E.g. Summer Sale 20%',
                        ),
                      ),
                      Gap(8.h),
                      TextField(
                        controller: _desc,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          hintText: "Internal notes (customers won't see this)",
                        ),
                      ),
                      Gap(20.h),
                      _section('Discount'),
                      Wrap(
                        spacing: 16.w,
                        children: [
                          _radio('Percentage (%)', 'percentage'),
                          _radio('Fixed Amount (QAR)', 'fixed'),
                          _radio('Free Shipping', 'free_shipping'),
                        ],
                      ),
                      Gap(8.h),
                      if (_discountType != 'free_shipping')
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _value,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: _discountType == 'percentage'
                                      ? 'Percentage (%)'
                                      : 'Amount (QAR)',
                                ),
                              ),
                            ),
                            Gap(12.w),
                            Expanded(
                              child: TextField(
                                controller: _cap,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Max Discount Cap (QAR)',
                                  hintText: 'No cap',
                                ),
                              ),
                            ),
                          ],
                        ),
                      Gap(20.h),
                      _section('Usage Restrictions'),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _totalUses,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Total Uses',
                                hintText: 'Unlimited',
                              ),
                            ),
                          ),
                          Gap(12.w),
                          Expanded(
                            child: TextField(
                              controller: _perCustomer,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Uses Per Customer',
                              ),
                            ),
                          ),
                          Gap(12.w),
                          Expanded(
                            child: TextField(
                              controller: _minOrder,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Min Order (QAR)',
                              ),
                            ),
                          ),
                        ],
                      ),
                      Gap(4.h),
                      CheckboxListTile(
                        value: _firstOrderOnly,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          'First order only',
                          style: TextStyles.cairo16BlackMedium,
                        ),
                        onChanged: (v) =>
                            setState(() => _firstOrderOnly = v ?? false),
                      ),
                      Gap(12.h),
                      _section('Applies To'),
                      _appliesRadio('All products', 'all'),
                      _appliesRadio('Specific products', 'products'),
                      _appliesRadio('Specific categories', 'categories'),
                      if (_appliesTo == 'products') ...[
                        Gap(8.h),
                        _SearchableMultiSelect(
                          label: 'Products',
                          loading: _targetsLoading,
                          options: _products
                              .map(
                                (p) => _PickerOption(
                                  id: p.id,
                                  label: p.name ?? p.id,
                                ),
                              )
                              .toList(),
                          selectedIds: _selectedProductIds,
                          onChanged: (ids) =>
                              setState(() => _selectedProductIds = ids),
                        ),
                      ],
                      if (_appliesTo == 'categories') ...[
                        Gap(8.h),
                        _SearchableMultiSelect(
                          label: 'Categories',
                          loading: _targetsLoading,
                          options: _categories
                              .map(
                                (c) => _PickerOption(
                                  id: c.id,
                                  label: c.content ?? c.slug,
                                ),
                              )
                              .toList(),
                          selectedIds: _selectedCategoryIds,
                          onChanged: (ids) =>
                              setState(() => _selectedCategoryIds = ids),
                        ),
                      ],
                      Gap(8.h),
                      SwitchListTile(
                        value: _isActive,
                        activeThumbColor: AppColors.mainDarkBlueColor,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Active',
                          style: TextStyles.cairo16BlackMedium,
                        ),
                        onChanged: (v) => setState(() => _isActive = v),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(String t) => Padding(
    padding: EdgeInsets.only(bottom: 8.h),
    child: Text(t, style: TextStyles.cairo16BlackBold),
  );

  Widget _radio(String label, String value) => InkWell(
    onTap: () => setState(() => _discountType = value),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<String>(
          value: value,
          groupValue: _discountType,
          onChanged: (v) => setState(() => _discountType = v!),
        ),
        Text(label, style: TextStyles.cairo14greyBlueRegular),
      ],
    ),
  );

  void _setAppliesTo(String value) {
    setState(() {
      _appliesTo = value;
      if (value != 'products') _selectedProductIds.clear();
      if (value != 'categories') _selectedCategoryIds.clear();
    });
  }

  Widget _appliesRadio(String label, String value) => InkWell(
    onTap: () => _setAppliesTo(value),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<String>(
          value: value,
          groupValue: _appliesTo,
          onChanged: (v) => _setAppliesTo(v!),
        ),
        Text(label, style: TextStyles.cairo14greyBlueRegular),
      ],
    ),
  );
}

class _PickerOption {
  const _PickerOption({required this.id, required this.label});
  final String id;
  final String label;
}

class _SearchableMultiSelect extends StatelessWidget {
  const _SearchableMultiSelect({
    required this.label,
    required this.loading,
    required this.options,
    required this.selectedIds,
    required this.onChanged,
  });

  final String label;
  final bool loading;
  final List<_PickerOption> options;
  final Set<String> selectedIds;
  final ValueChanged<Set<String>> onChanged;

  Future<void> _open(BuildContext context) async {
    var query = '';
    final working = Set<String>.from(selectedIds);
    final result = await showDialog<Set<String>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final filtered = options
              .where((o) => o.label.toLowerCase().contains(query.toLowerCase()))
              .toList();
          return AlertDialog(
            title: Text('Select $label'),
            content: SizedBox(
              width: 480,
              height: 420,
              child: Column(
                children: [
                  TextField(
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Search $label',
                      prefixIcon: const Icon(Icons.search),
                    ),
                    onChanged: (value) =>
                        setDialogState(() => query = value.trim()),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (_, index) {
                        final option = filtered[index];
                        return CheckboxListTile(
                          value: working.contains(option.id),
                          title: Text(option.label),
                          onChanged: (checked) => setDialogState(() {
                            checked == true
                                ? working.add(option.id)
                                : working.remove(option.id);
                          }),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, working),
                child: const Text('Done'),
              ),
            ],
          );
        },
      ),
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: loading ? null : () => _open(context),
      icon: loading
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.search),
      label: Text(
        selectedIds.isEmpty
            ? 'Select $label'
            : '${selectedIds.length} selected',
      ),
    );
  }
}
