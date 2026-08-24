import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/routing/app_router.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/users/data/models/brand_owner_detail_model.dart';
import 'package:labees_dashboard/features/users/data/models/brand_owner_stats_model.dart';
import 'package:labees_dashboard/features/users/data/models/update_brand_owner_request_model.dart';
import 'package:labees_dashboard/features/users/data/models/vendor_product_model.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_cubit.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_state.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/vendor_detail_info_panel.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/vendor_detail_stat_card.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/vendor_details_header_widgets.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/vendor_products_table.dart';

class VendorDetailsScreen extends StatefulWidget {
  const VendorDetailsScreen({super.key, required this.brandOwnerId});

  final String brandOwnerId;

  static const String routePath = '/admin/vendor-details';

  @override
  State<VendorDetailsScreen> createState() => _VendorDetailsScreenState();
}

class _VendorDetailsScreenState extends State<VendorDetailsScreen> {
  bool _isEditing = false;
  BrandOwnerDetailModel? _loadedProfile;
  Gender? _selectedGender;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  // TODO(#006): banking/address controllers unused — their panel fields are
  // commented out pending API support.
  // late final TextEditingController _addressCtrl;
  // late final TextEditingController _bankNameCtrl;
  // late final TextEditingController _ibanCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _emailCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    // TODO(#006): _addressCtrl = TextEditingController();
    // TODO(#006): _bankNameCtrl = TextEditingController();
    // TODO(#006): _ibanCtrl = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cubit = context.read<UsersCubit>();
      cubit.fetchVendorProfile(widget.brandOwnerId);
      cubit.fetchVendorStats(widget.brandOwnerId);
      cubit.fetchVendorRevenue(widget.brandOwnerId);
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    // TODO(#006): _addressCtrl.dispose();
    // TODO(#006): _bankNameCtrl.dispose();
    // TODO(#006): _ibanCtrl.dispose();
    super.dispose();
  }

  void _onEditTap() {
    if (_loadedProfile != null) {
      _nameCtrl.text = _loadedProfile!.fullName;
      _emailCtrl.text = _loadedProfile!.email;
      _phoneCtrl.text = _loadedProfile!.phoneNumber ?? '';
      _selectedGender = _loadedProfile!.gender;
    }
    setState(() => _isEditing = true);
  }

  void _onCancelTap() => setState(() {
    _isEditing = false;
    _selectedGender = _loadedProfile?.gender;
  });

  void _onSaveTap() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final request = UpdateBrandOwnerRequestModel(
      fullName: _nameCtrl.text.trim(),
      phoneNumber: _phoneCtrl.text.trim().isEmpty
          ? null
          : _phoneCtrl.text.trim(),
      // FR-017: gender replaces the (now hidden) brand name in edit mode.
      gender: _selectedGender,
    );
    context.read<UsersCubit>().saveVendor(widget.brandOwnerId, request);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UsersCubit, UsersState>(
      listenWhen: (_, curr) =>
          curr is VendorProfileSuccess ||
          curr is SaveVendorSuccess ||
          curr is SaveVendorError,
      listener: (context, state) {
        state.whenOrNull(
          vendorProfileSuccess: (profile) {
            _loadedProfile = profile;
            context.read<UsersCubit>().fetchVendorProducts();
          },
          saveVendorSuccess: () {
            AppNotifications.showSuccess(context, 'Vendor saved successfully');
            setState(() => _isEditing = false);
          },
          saveVendorError: (message) {
            AppNotifications.showError(context, message);
          },
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.whiteColor,
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: 20.h),
              _buildAdminStoreControls(),
              SizedBox(height: 20.h),
              _buildStoreCapabilities(),
              SizedBox(height: 40.h),
              _buildStatCards(),
              SizedBox(height: 40.h),
              _buildInfoAndChartRow(),
              SizedBox(height: 30.h),
              _buildProductsPanel(),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminStoreControls() {
    final brandId = _loadedProfile?.brand?.id ?? _loadedProfile?.brandId;
    return Row(
      children: [
        FilledButton.icon(
          onPressed: brandId == null
              ? null
              : () => context.push(adminEditVendorStorePath, extra: brandId),
          icon: const Icon(Icons.storefront_outlined),
          label: const Text('Edit full store'),
        ),
        SizedBox(width: 12.w),
        FilledButton.icon(
          onPressed: brandId == null
              ? null
              : () => context.push(adminAddProductPath, extra: brandId),
          icon: const Icon(Icons.add_box_outlined),
          label: const Text('Add product for vendor'),
        ),
        SizedBox(width: 12.w),
        const Expanded(
          child: Text(
            'Admins can manage the store profile, logo, banner, categories, contact, pickup location and products without signing into the vendor account.',
          ),
        ),
      ],
    );
  }

  Widget _buildStoreCapabilities() {
    return BlocBuilder<UsersCubit, UsersState>(
      buildWhen: (_, current) =>
          current is VendorProfileLoading ||
          current is VendorProfileSuccess ||
          current is VendorProfileError ||
          current is SaveVendorLoading ||
          current is SaveVendorError,
      builder: (context, state) {
        final profile = state.maybeWhen(
          vendorProfileSuccess: (value) => value,
          orElse: () => _loadedProfile,
        );
        final enabled = profile?.brand?.couponsEnabled ?? false;
        final saving = state is SaveVendorLoading;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
          decoration: BoxDecoration(
            color: AppColors.offWhiteColor,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: AppColors.greyBlueColor.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.sell_outlined,
                size: 22.sp,
                color: AppColors.mainDarkBlueColor,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Coupon creation',
                      style: TextStyle(
                        fontFamily: FontFamilyHelper.cairo,
                        fontSize: 14.sp,
                        fontWeight: FontWeightHelper.bold,
                        color: AppColors.mainDarkBlueColor,
                      ),
                    ),
                    Text(
                      enabled
                          ? 'This store can create and manage coupons.'
                          : 'Coupon tools are hidden from this store until enabled.',
                      style: TextStyle(
                        fontFamily: FontFamilyHelper.cairo,
                        fontSize: 12.sp,
                        color: AppColors.greyBlueColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (saving)
                SizedBox(
                  width: 20.r,
                  height: 20.r,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Switch(
                  value: enabled,
                  activeThumbColor: AppColors.mainDarkBlueColor,
                  onChanged: profile == null
                      ? null
                      : (value) =>
                            context.read<UsersCubit>().setVendorCouponsEnabled(
                              widget.brandOwnerId,
                              value,
                            ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return BlocBuilder<UsersCubit, UsersState>(
      buildWhen: (_, curr) =>
          curr is VendorProfileLoading ||
          curr is VendorProfileSuccess ||
          curr is VendorProfileError ||
          curr is SaveVendorLoading ||
          curr is SaveVendorSuccess ||
          curr is SaveVendorError,
      builder: (context, state) {
        final profile = state.maybeWhen(
          vendorProfileSuccess: (p) => p,
          orElse: () => null,
        );
        final isLoading = state is VendorProfileLoading;
        final isSaving = state is SaveVendorLoading;

        final initials = _initials(profile?.fullName);
        final title = profile != null
            ? 'Vendor Details / ${profile.brand?.name ?? profile.fullName}'
            : 'Vendor Details';
        final joinedAt = profile != null
            ? 'Joined ${DateFormat('MMM d, y').format(profile.createdAt)}'
            : '';

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: 55.r,
              width: 55.r,
              decoration: const BoxDecoration(
                color: Color(0xFF932DEA),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: isLoading
                  ? SizedBox(
                      width: 20.r,
                      height: 20.r,
                      child: const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      initials,
                      style: TextStyle(
                        fontFamily: FontFamilyHelper.cairo,
                        fontSize: 15.sp,
                        fontWeight: FontWeightHelper.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: FontFamilyHelper.changa,
                          fontSize: 20.sp,
                          fontWeight: FontWeightHelper.bold,
                          color: AppColors.mainDarkBlueColor,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      VendorDetailsStatusBadge(
                        label: _isEditing ? 'Editing' : 'Active',
                        bgColor: _isEditing
                            ? AppColors.greyBlueColor.withValues(alpha: 0.2)
                            : AppColors.approvedBadgeBg,
                        textColor: _isEditing
                            ? AppColors.mainDarkBlueColor
                            : const Color(0xFF115915),
                      ),
                    ],
                  ),
                  if (joinedAt.isNotEmpty)
                    Text(
                      joinedAt,
                      style: TextStyle(
                        fontFamily: FontFamilyHelper.cairo,
                        fontSize: 14.sp,
                        fontWeight: FontWeightHelper.medium,
                        color: AppColors.greyBlueColor,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(width: 16.w),
            if (_isEditing) ...[
              VendorDetailsOutlineButton(
                label: 'Cancel',
                icon: Icons.close,
                textColor: AppColors.mainDarkBlueColor,
                onTap: _onCancelTap,
              ),
              SizedBox(width: 10.w),
              VendorDetailsFilledButton(
                label: 'Save Changes',
                icon: Icons.save_outlined,
                bgColor: AppColors.mainDarkBlueColor,
                onTap: _onSaveTap,
                isLoading: isSaving,
              ),
            ] else ...[
              VendorDetailsOutlineButton(
                label: 'Edit Vendor',
                icon: Icons.edit_outlined,
                textColor: AppColors.mainDarkBlueColor,
                onTap: _onEditTap,
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildStatCards() {
    return BlocBuilder<UsersCubit, UsersState>(
      buildWhen: (_, curr) =>
          curr is VendorStatsLoading ||
          curr is VendorStatsSuccess ||
          curr is VendorStatsError,
      builder: (context, state) {
        return state.maybeWhen(
          vendorStatsLoading: () =>
              const Center(child: CircularProgressIndicator()),
          vendorStatsSuccess: (stats) => _statCardsRow(stats),
          vendorStatsError: (message) => SizedBox(
            height: 120.h,
            child: ErrorRetryWidget(
              message: message,
              onRetry: () => context.read<UsersCubit>().fetchVendorStats(
                widget.brandOwnerId,
              ),
            ),
          ),
          orElse: () => const SizedBox.shrink(),
        );
      },
    );
  }

  Widget _statCardsRow(BrandOwnerStatsModel stats) {
    return Wrap(
      spacing: 16.w,
      runSpacing: 16.h,
      children: [
        VendorDetailStatCard(
          icon: Icons.attach_money,
          iconBgColor: AppColors.mainDarkBlueColor,
          iconColor: Colors.white,
          title: 'Total Revenue',
          value: '${stats.totalRevenue.toStringAsFixed(1)} QAR',
        ),
        VendorDetailStatCard(
          icon: Icons.shopping_bag_outlined,
          iconBgColor: AppColors.mainDarkBlueColor,
          iconColor: Colors.white,
          title: 'Total Orders',
          value: '${stats.totalOrders}',
        ),
        VendorDetailStatCard(
          icon: Icons.grid_view_outlined,
          iconBgColor: AppColors.mainDarkBlueColor,
          iconColor: Colors.white,
          title: 'Total Products',
          value: '${stats.totalProducts}',
        ),
        VendorDetailStatCard(
          icon: Icons.star_outlined,
          iconBgColor: const Color(0xFFFEF3C7),
          iconColor: const Color(0xFFD97706),
          title: 'Avg Rating',
          value: stats.avgRating.toStringAsFixed(1),
        ),
      ],
    );
  }

  Widget _buildInfoAndChartRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 300.w,
          child: BlocBuilder<UsersCubit, UsersState>(
            buildWhen: (_, curr) =>
                curr is VendorProfileLoading ||
                curr is VendorProfileSuccess ||
                curr is VendorProfileError,
            builder: (context, state) {
              return state.maybeWhen(
                vendorProfileLoading: () =>
                    const Center(child: CircularProgressIndicator()),
                vendorProfileError: (message) => ErrorRetryWidget(
                  message: message,
                  onRetry: () => context.read<UsersCubit>().fetchVendorProfile(
                    widget.brandOwnerId,
                  ),
                ),
                vendorProfileSuccess: (profile) => Form(
                  key: _formKey,
                  child: VendorDetailInfoPanel(
                    isEditing: _isEditing,
                    profile: profile,
                    nameCtrl: _nameCtrl,
                    emailCtrl: _emailCtrl,
                    phoneCtrl: _phoneCtrl,
                    selectedGender: _selectedGender,
                    onGenderSelected: (g) =>
                        setState(() => _selectedGender = g),
                    // TODO(#006): addressCtrl: _addressCtrl,
                    // TODO(#006): bankNameCtrl: _bankNameCtrl,
                    // TODO(#006): ibanCtrl: _ibanCtrl,
                  ),
                ),
                orElse: () => const SizedBox.shrink(),
              );
            },
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: BlocBuilder<UsersCubit, UsersState>(
            buildWhen: (_, curr) =>
                curr is VendorRevenueLoading ||
                curr is VendorRevenueSuccess ||
                curr is VendorRevenueError,
            builder: (context, state) {
              return state.maybeWhen(
                vendorRevenueLoading: () =>
                    const Center(child: CircularProgressIndicator()),
                vendorRevenueError: (message) => SizedBox(
                  height: 200.h,
                  child: ErrorRetryWidget(
                    message: message,
                    onRetry: () => context
                        .read<UsersCubit>()
                        .fetchVendorRevenue(widget.brandOwnerId),
                  ),
                ),
                vendorRevenueSuccess: (chart) =>
                    VendorPerformanceCard(chart: chart),
                orElse: () => const SizedBox.shrink(),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProductsPanel() {
    return BlocBuilder<UsersCubit, UsersState>(
      buildWhen: (_, curr) =>
          curr is VendorProductsLoading ||
          curr is VendorProductsSuccess ||
          curr is VendorProductsError,
      builder: (context, state) {
        // FR-019: keep the table mounted during a fetch/search and drive the
        // unified AppTable loading skeleton via `isLoading` (matching the
        // order-history loading), instead of swapping in a full-screen spinner.
        return state.maybeWhen(
          vendorProductsError: (message) => SizedBox(
            height: 120.h,
            child: ErrorRetryWidget(
              message: message,
              onRetry: () => context.read<UsersCubit>().fetchVendorProducts(),
            ),
          ),
          orElse: () {
            final cubit = context.read<UsersCubit>();
            final isLoading = state is VendorProductsLoading;
            final products = state.maybeWhen(
              vendorProductsSuccess: (p) => p,
              orElse: () => const <VendorProductModel>[],
            );
            return VendorProductsTable(
              products: products,
              brandId: _loadedProfile?.brand?.id ?? _loadedProfile?.brandId,
              currentPage: cubit.vendorProductsPage,
              totalPages: cubit.vendorProductsTotalPages,
              onPageChanged: cubit.loadVendorProductsPage,
              isLoading: isLoading,
            );
          },
        );
      },
    );
  }

  String _initials(String? name) {
    if (name == null || name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }
}
