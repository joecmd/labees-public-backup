import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/users/data/models/customer_detail_model.dart';
import 'package:labees_dashboard/features/users/data/models/update_customer_request_model.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_cubit.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_state.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/customer_activity_insights_card.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/customer_info_card.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/customer_order_history_table.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/vendor_detail_stat_card.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/vendor_details_header_widgets.dart';

/// Screen: Admin – Customer Details
///
/// Displays customer profile stats, customer info card, activity insights,
/// order history table, and danger zone.
class CustomerDetailsScreen extends StatefulWidget {
  const CustomerDetailsScreen({super.key, required this.customerId});

  final String customerId;

  static const String routePath = '/admin/customer-details';

  @override
  State<CustomerDetailsScreen> createState() => _CustomerDetailsScreenState();
}

class _CustomerDetailsScreenState extends State<CustomerDetailsScreen> {
  bool _isEditing = false;
  CustomerDetailModel? _loadedProfile;
  Gender? _selectedGender;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _emailCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cubit = context.read<UsersCubit>();
      cubit.fetchCustomerDetail(widget.customerId);
      cubit.fetchCustomerStats(widget.customerId);
      cubit.fetchCustomerActivity(widget.customerId);
      cubit.fetchCustomerOrders(widget.customerId);
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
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
    final request = UpdateCustomerRequestModel(
      fullName: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      phoneNumber: _phoneCtrl.text.trim().isEmpty
          ? null
          : _phoneCtrl.text.trim(),
      gender: _selectedGender,
    );
    context.read<UsersCubit>().saveCustomer(widget.customerId, request);
  }

  // void _onDeleteTap() {
  //   showDialog(
  //     context: context,
  //     builder: (_) => VendorDetailsConfirmDialog(
  //       title: 'Delete Customer',
  //       message:
  //           'Once you delete a customer account, there is no going back. Please be certain.',
  //       confirmLabel: 'Delete',
  //       confirmColor: AppColors.redColor,
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UsersCubit, UsersState>(
      listenWhen: (_, curr) =>
          curr is CustomerProfileSuccess ||
          curr is SaveCustomerSuccess ||
          curr is SaveCustomerError,
      listener: (context, state) {
        state.whenOrNull(
          customerProfileSuccess: (profile) {
            _loadedProfile = profile;
          },
          saveCustomerSuccess: () {
            AppNotifications.showSuccess(
              context,
              'Customer saved successfully',
            );
            setState(() => _isEditing = false);
          },
          saveCustomerError: (message) {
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
              SizedBox(height: 40.h),
              _buildStatCards(),
              SizedBox(height: 40.h),
              _buildInfoAndActivityRow(),
              SizedBox(height: 30.h),
              _buildOrdersPanel(),
              // SizedBox(height: 20.h),
              // _buildDangerZone(),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return BlocBuilder<UsersCubit, UsersState>(
      buildWhen: (_, curr) =>
          curr is CustomerProfileLoading ||
          curr is CustomerProfileSuccess ||
          curr is CustomerProfileError ||
          curr is SaveCustomerLoading ||
          curr is SaveCustomerSuccess ||
          curr is SaveCustomerError,
      builder: (context, state) {
        final profile = state.maybeWhen(
          customerProfileSuccess: (p) => p,
          orElse: () => null,
        );
        final isSaving = state is SaveCustomerLoading;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'User Management / ',
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 14.sp,
                      fontWeight: FontWeightHelper.medium,
                      color: AppColors.greyBlueColor,
                    ),
                  ),
                  TextSpan(
                    text: 'Customer Details',
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 16.sp,
                      fontWeight: FontWeightHelper.bold,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          profile?.fullName ?? 'Customer',
                          style: TextStyle(
                            fontFamily: FontFamilyHelper.changa,
                            fontSize: 25.sp,
                            fontWeight: FontWeightHelper.bold,
                            color: AppColors.mainDarkBlueColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 10.w),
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
                ),
                if (_isEditing) ...[
                  SizedBox(width: 10.w),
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
                  SizedBox(width: 10.w),
                  VendorDetailsOutlineButton(
                    label: 'Edit Customer',
                    icon: Icons.edit_outlined,
                    textColor: AppColors.mainDarkBlueColor,
                    onTap: _onEditTap,
                  ),
                ],
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCards() {
    return Wrap(
      spacing: 16.w,
      runSpacing: 16.h,
      children: [
        // Profile-based stat cards (totalOrders, totalSpent)
        BlocBuilder<UsersCubit, UsersState>(
          buildWhen: (_, curr) =>
              curr is CustomerProfileLoading ||
              curr is CustomerProfileSuccess ||
              curr is CustomerProfileError,
          builder: (context, state) {
            final profile = state.maybeWhen(
              customerProfileSuccess: (p) => p,
              orElse: () => null,
            );
            final isLoading = state is CustomerProfileLoading;

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                VendorDetailStatCard(
                  icon: Icons.shopping_bag_outlined,
                  iconBgColor: AppColors.mainDarkBlueColor,
                  iconColor: Colors.white,
                  title: 'Total Orders',
                  value: isLoading ? '...' : '${profile?.totalOrders ?? 0}',
                  // TODO(#issue): note: 'Last Order: X days ago' — not in API yet
                ),
                SizedBox(width: 16.w),
                VendorDetailStatCard(
                  icon: Icons.attach_money,
                  iconBgColor: AppColors.mainDarkBlueColor,
                  iconColor: Colors.white,
                  title: 'Total Spent',
                  value: isLoading
                      ? '...'
                      : '${(profile?.totalSpent ?? 0).toStringAsFixed(2)} QAR',
                  // TODO(#issue): growthLabel/growthColor — not in API yet
                ),
              ],
            );
          },
        ),

        // Stats-based stat cards (avgOrderValue, totalReturns)
        BlocBuilder<UsersCubit, UsersState>(
          buildWhen: (_, curr) =>
              curr is CustomerStatsLoading ||
              curr is CustomerStatsSuccess ||
              curr is CustomerStatsError,
          builder: (context, state) {
            final stats = state.maybeWhen(
              customerStatsSuccess: (s) => s,
              orElse: () => null,
            );
            final isLoading = state is CustomerStatsLoading;
            final isError = state is CustomerStatsError;

            if (isError) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VendorDetailStatCard(
                    icon: Icons.star_outlined,
                    iconBgColor: const Color(0xFFFEF3C7),
                    iconColor: const Color(0xFFD97706),
                    title: 'Avg Order Value',
                    value: '—',
                  ),
                  SizedBox(width: 16.w),
                  VendorDetailStatCard(
                    icon: Icons.swap_horiz_outlined,
                    iconBgColor: AppColors.mainDarkBlueColor,
                    iconColor: Colors.white,
                    title: 'Total Returns',
                    value: '—',
                  ),
                ],
              );
            }

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                VendorDetailStatCard(
                  icon: Icons.star_outlined,
                  iconBgColor: const Color(0xFFFEF3C7),
                  iconColor: const Color(0xFFD97706),
                  title: 'Avg Order Value',
                  value: isLoading
                      ? '...'
                      : '${(stats?.avgOrderValue ?? 0).toStringAsFixed(2)} QAR',
                  // TODO(#issue): note: 'High Value Customer' — threshold logic not in API yet
                ),
                SizedBox(width: 16.w),
                VendorDetailStatCard(
                  icon: Icons.swap_horiz_outlined,
                  iconBgColor: AppColors.mainDarkBlueColor,
                  iconColor: Colors.white,
                  title: 'Total Returns',
                  value: isLoading ? '...' : '${stats?.totalReturns ?? 0}',
                  // TODO(#issue): note: 'Rate X%' — not in API yet
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildInfoAndActivityRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Info card — driven by customerProfile*
        Expanded(
          flex: 2,
          child: BlocBuilder<UsersCubit, UsersState>(
            buildWhen: (_, curr) =>
                curr is CustomerProfileLoading ||
                curr is CustomerProfileSuccess ||
                curr is CustomerProfileError,
            builder: (context, state) {
              return state.maybeWhen(
                customerProfileLoading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                customerProfileError: (message) => ErrorRetryWidget(
                  onRetry: () => context.read<UsersCubit>().fetchCustomerDetail(
                    widget.customerId,
                  ),
                ),
                customerProfileSuccess: (profile) => Form(
                  key: _formKey,
                  child: CustomerInfoCard(
                    profile: profile,
                    isEditing: _isEditing,
                    nameCtrl: _nameCtrl,
                    emailCtrl: _emailCtrl,
                    phoneCtrl: _phoneCtrl,
                    selectedGender: _selectedGender,
                    onGenderSelected: (g) =>
                        setState(() => _selectedGender = g),
                  ),
                ),
                orElse: () => CustomerInfoCard(
                  isEditing: _isEditing,
                  nameCtrl: _nameCtrl,
                  emailCtrl: _emailCtrl,
                  phoneCtrl: _phoneCtrl,
                  selectedGender: _selectedGender,
                  onGenderSelected: (g) => setState(() => _selectedGender = g),
                ),
              );
            },
          ),
        ),

        SizedBox(width: 16.w),

        // Activity insights — driven by customerActivity*
        SizedBox(
          width: 300.w,
          child: BlocBuilder<UsersCubit, UsersState>(
            buildWhen: (_, curr) =>
                curr is CustomerActivityLoading ||
                curr is CustomerActivitySuccess ||
                curr is CustomerActivityError,
            builder: (context, state) {
              return state.maybeWhen(
                customerActivityLoading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                customerActivityError: (message) => ErrorRetryWidget(
                  onRetry: () => context
                      .read<UsersCubit>()
                      .fetchCustomerActivity(widget.customerId),
                ),
                customerActivitySuccess: (activities) =>
                    CustomerActivityInsightsCard(activities: activities),
                orElse: () =>
                    const CustomerActivityInsightsCard(activities: []),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOrdersPanel() {
    return CustomerOrderHistoryTable(
      pagingController: context
          .read<UsersCubit>()
          .customerOrdersPagingController,
    );
  }

  // Widget _buildDangerZone() {
  //   return Container(
  //     padding: EdgeInsets.all(20.w),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       border: Border.all(color: AppColors.redColor.withValues(alpha: 0.3)),
  //       borderRadius: BorderRadius.circular(20.r),
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Text(
  //           'Danger Zone',
  //           style: TextStyle(
  //             fontFamily: FontFamilyHelper.cairo,
  //             fontSize: 18.sp,
  //             fontWeight: FontWeightHelper.bold,
  //             color: AppColors.redColor,
  //           ),
  //         ),
  //         SizedBox(height: 12.h),
  //         AppTextButton(
  //           text: 'Delete Customer Account',
  //           onPressed: _onDeleteTap,
  //           // TODO(#issue): Wire delete when customer delete API is available
  //         ),
  //       ],
  //     ),
  //   );
  // }
}
